#!/usr/bin/env python3
"""Runs a command that may never end, and stops it and all that it started.

    tools/limited.py --seconds N --gb N COMMAND [ARGUMENT...]

Everything under the command is killed once it has run N seconds, or once its
processes hold N gigabytes between them, compressed and swapped memory included.
What the command leaves running when it ends is killed too, and that is a
failure. The status is the command's own, or 124 for the time, 125 for the memory
and 126 for processes left running.
"""

import argparse
import ctypes
import os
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


def look(known):
    """Adds to `known`, which maps a process to its start time, all that those
    in it have started, drops the ones that are gone, and returns the bytes they
    hold. A number whose start time has changed is another process's."""
    held = 0
    left = list(known)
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


def end(known):
    """Kills all that `known` holds and all that they have started since."""
    while known:
        look(known)
        for pid in list(known):
            try:
                os.kill(pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        time.sleep(EVERY)


def run(command, seconds, gigabytes):
    """The command's status and why it was stopped, or None when it was not."""
    child = subprocess.Popen(command)
    known = {}
    first = usage(child.pid)
    if first:
        known[child.pid] = first[1]
    began = time.monotonic()
    try:
        while child.poll() is None:
            held = look(known)
            if held > gigabytes * (1 << 30):
                return 125, f"stopped with {held / (1 << 30):.1f} GB of memory"
            if time.monotonic() - began > seconds:
                return 124, f"stopped after {seconds:g} seconds"
            time.sleep(EVERY)
        known.pop(child.pid, None)
        look(known)
        if known:
            return 126, f"left {len(known)} processes running"
        # A command that a signal ended has the status a shell gives it.
        status = child.returncode
        return (128 - status if status < 0 else status), None
    finally:
        # The child is reaped as it goes, or it would never be gone.
        if child.poll() is None:
            end_child(child, known)
        end(known)


def end_child(child, known):
    look(known)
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
    parser.add_argument("command", nargs=argparse.REMAINDER)
    given = parser.parse_args()
    if not given.command:
        parser.error("no command")
    for signum in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
        signal.signal(signum, stop)
    try:
        status, why = run(given.command, given.seconds, given.gb)
    except OSError as error:
        status, why = 127, error.strerror
    if why:
        print(f"tools/limited.py: {given.command[0]}: {why}", file=sys.stderr)
    sys.exit(status)


if __name__ == "__main__":
    main()
