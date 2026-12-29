#!/usr/bin/env python3
"""Runs a command that may never end, and stops it and all that it started.

    tools/limited.py --seconds N --gb N [--processes N] COMMAND [ARGUMENT...]

Everything under the command is killed once it has run N seconds, or once its
processes hold N gigabytes between them, compressed and swapped memory included,
or once there are more than N of them, 300 unless it says otherwise. The system
itself keeps them from starting many more than that before they are stopped: the
limit of the user is one for all programs, and nothing else could start any.
What the command leaves running when it ends is killed too, and that is a
failure. The status is the command's own, or 123 for the processes, 124 for the
time, 125 for the memory and 126 for processes left running.
"""

import argparse
import ctypes
import os
import resource
import signal
import struct
import subprocess
import sys
import time

# How often to look, in seconds. A loop can take gigabytes in one.
EVERY = 0.02
MAC = sys.platform == "darwin"
LIBPROC = ctypes.CDLL("/usr/lib/libproc.dylib") if MAC else None
# Where `struct rusage_info_v2` has the footprint, and the start time after it.
FOOTPRINT = 72
# What `proc_listpids` lists: the processes of a group, or of a user.
OF_GROUP = 2
OF_USER = 4


def usage(pid):
    """The bytes process `pid` holds and when it started, or None once it is
    gone."""
    if MAC:
        raw = ctypes.create_string_buffer(1024)
        if LIBPROC.proc_pid_rusage(pid, 2, raw) != 0:
            return None
        return struct.unpack_from("<QQ", raw, FOOTPRINT)
    try:
        with open(f"/proc/{pid}/stat") as f:
            # The name before the last `)` may hold blanks.
            fields = f.read().rsplit(")", 1)[1].split()
    except OSError:
        return None
    if fields[0] == "Z":
        return None
    return int(fields[21]) * os.sysconf("SC_PAGE_SIZE"), int(fields[19])


def children(pid):
    if MAC:
        raw = (ctypes.c_int * 4096)()
        count = LIBPROC.proc_listchildpids(pid, raw, ctypes.sizeof(raw))
        return raw[:max(0, min(count, 4096))]
    try:
        with open(f"/proc/{pid}/task/{pid}/children") as f:
            return [int(child) for child in f.read().split()]
    except OSError:
        return []


def listed(kind, of):
    raw = (ctypes.c_int * 65536)()
    size = LIBPROC.proc_listpids(kind, of, raw, ctypes.sizeof(raw))
    return [pid for pid in raw[:max(0, size) // ctypes.sizeof(ctypes.c_int)] if pid]


def of_group(group):
    """The processes of a group, without the one that holds it."""
    if MAC:
        return [pid for pid in listed(OF_GROUP, group) if pid != group]
    found = []
    for name in os.listdir("/proc"):
        try:
            if name.isdigit() and int(name) != group and os.getpgid(int(name)) == group:
                found.append(int(name))
        except OSError:
            pass
    return found


def of_user():
    """How many processes this user has, whoever started them."""
    if MAC:
        return len(listed(OF_USER, os.getuid()))
    # Threads count there as well.
    count = 0
    for name in os.listdir("/proc"):
        try:
            if name.isdigit() and os.stat(f"/proc/{name}").st_uid == os.getuid():
                count += len(os.listdir(f"/proc/{name}/task"))
        except OSError:
            pass
    return count


def hold():
    """Starts a process that does nothing but hold a group, and returns its number,
    which is the group's, and what has to stay open. When that is closed, even
    because this program was killed, the holder kills the group and itself."""
    ours, held = os.pipe()
    pid = os.fork()
    if pid == 0:
        os.setpgid(0, 0)
        for number in (0, 1, 2, held):
            os.close(number)
        os.read(ours, 1)
        os.killpg(0, signal.SIGKILL)
    os.close(ours)
    try:
        os.setpgid(pid, pid)
    except OSError:
        # It has done so itself.
        pass
    return pid, held


def bound(processes, group):
    """What the child does first: it joins the group, and lowers the user's limit for
    itself and all that it starts, to twice `processes` more than there are."""
    soft, hard = resource.getrlimit(resource.RLIMIT_NPROC)
    most = of_user() + 2 * processes
    if soft != resource.RLIM_INFINITY:
        most = min(most, soft)

    def lower():
        os.setpgid(0, group)
        resource.setrlimit(resource.RLIMIT_NPROC, (most, hard))

    return lower


def look(known, group):
    """Adds to `known`, which maps a process to its start time, all that are in the
    group and all that those have started, drops the ones that are gone, and
    returns the bytes they hold. A number whose start time has changed is another
    process's."""
    held = 0
    # One whose parent has ended is found by the group alone, and one that has left
    # the group by its parent.
    left = list(set(known) | set(of_group(group)))
    while left:
        pid = left.pop()
        now = usage(pid)
        if now is None or known.get(pid, now[1]) != now[1]:
            known.pop(pid, None)
            continue
        known[pid] = now[1]
        held += now[0]
        left += [child for child in children(pid) if child not in known]
    return held


def end(known, group):
    """Kills all that `known` and the group hold and all that they start."""
    while True:
        look(known, group)
        if not known:
            return
        for pid in list(known):
            try:
                os.kill(pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        time.sleep(EVERY)


def run(command, seconds, gigabytes, processes):
    """The command's status and why it was stopped, or None when it was not."""
    group, held_open = hold()
    try:
        return watch(command, seconds, gigabytes, processes, group)
    finally:
        os.close(held_open)
        os.waitpid(group, 0)


def watch(command, seconds, gigabytes, processes, group):
    child = subprocess.Popen(command, preexec_fn=bound(processes, group))
    known = {}
    first = usage(child.pid)
    if first:
        known[child.pid] = first[1]
    began = time.monotonic()
    try:
        while child.poll() is None:
            held = look(known, group)
            if len(known) > processes:
                return 123, f"stopped with {len(known)} processes"
            if held > gigabytes * (1 << 30):
                return 125, f"stopped with {held / (1 << 30):.1f} GB of memory"
            if time.monotonic() - began > seconds:
                return 124, f"stopped after {seconds:g} seconds"
            time.sleep(EVERY)
        known.pop(child.pid, None)
        look(known, group)
        if known:
            return 126, f"left {len(known)} processes running"
        # A command that a signal ended has the status a shell gives it.
        status = child.returncode
        return (128 - status if status < 0 else status), None
    finally:
        # The child is reaped as it goes, or it would never be gone.
        if child.poll() is None:
            end_child(child, known, group)
        end(known, group)


def end_child(child, known, group):
    look(known, group)
    child.kill()
    child.wait()
    known.pop(child.pid, None)


def stop(signum, frame):
    # As an exception, so that `run` stops what it started.
    sys.exit(128 + signum)


def main():
    parser = argparse.ArgumentParser(description="Runs a command within limits.")
    parser.add_argument("--seconds", type=float, required=True)
    parser.add_argument("--gb", type=float, required=True)
    parser.add_argument("--processes", type=int, default=300)
    parser.add_argument("command", nargs=argparse.REMAINDER)
    given = parser.parse_args()
    if not given.command:
        parser.error("no command")
    for signum in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
        signal.signal(signum, stop)
    try:
        status, why = run(given.command, given.seconds, given.gb, given.processes)
    except OSError as error:
        status, why = 127, error.strerror
    if why:
        print(f"tools/limited.py: {given.command[0]}: {why}", file=sys.stderr)
    sys.exit(status)


if __name__ == "__main__":
    main()
