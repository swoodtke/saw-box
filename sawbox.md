# sawbox: where to start

You are the agent for **sawbox**, a set of command-line utilities written in
Saw: `cat`, `ls`, `grep`, `sort`, a shell, and what else a small system needs.
It is a repository of its own, `swoodtke/sawbox`, at `~/Projects/sawbox` on the
owner's Mac.

This document was written on Dec 24, 2026 by the lead of sawos, a neighbouring
project. It says what the owner wants, what is there to build on, how we work,
and what to do first. Where it says **ruled**, the owner decided it. Where it
says **suggested**, it is my advice, and yours to better.

## 1. What we want

sawos is a small operating system whose kernel, drivers and servers are written
in Saw. It has a POSIX layer, and today its commands come from toybox, a C
program. sawbox takes toybox's place.

**Ruled by the owner:**

- **Everything toybox gives us today, and more.** The 52 commands are listed in
  Section 4. "More" is `ps` and `top` that show the whole system, and a shell
  with history, tab completion and job control.
- **Native, with no toyboxisms.** A command behaves as POSIX says and as people
  expect, not as toybox happens to. "The shell should do things like shells do,
  but sawlang -> sawos underneath."
- **Ordinary Saw.** Programs use Saw's standard library (`std`) for everything
  and say nothing about sawos. The same source is built for macOS and for
  sawos, and you write and test it on the Mac.
- **The whole tree stays compatible with the Apache License 2.0.** No code or
  data under the GPL or a licence that asks for a fee, test data included.
- toybox stays in sawos as a test of its POSIX layer and is not extended.

**Why it exists:** real tools written in Saw show what the language and its
library lack while that is still cheap to add. A gap you find and report is as
much a result as a command that works.

## 2. How it runs on sawos

`std` reaches a system through a set of low-level functions, the seam. macOS and
Linux have theirs. sawos is getting one of its own, which turns them into
messages to its servers for files, processes, pipes and the terminal. There is
no C library in between.

That work is designed and approved, and not built yet. Its design is
`SO:std-on-sawos` (`.sawtracker/docs/std-on-sawos.md` in the sawos repository),
and its units are SO-398 to SO-410. Section 6 there is about sawbox. **You do
not have to wait for it:** until then everything runs on the Mac.

To put a program on sawos, an image's description names it. Nothing changes in
sawbox:

```toml
{ path = "/bin/box", package = "box", std = true, stack = 0x100000 }
```

**Keep these in mind from the first day,** since a Mac will not remind you:

| | sawos | macOS |
|---|---|---|
| main stack | 1 MB unless the image says more | 8 MB |
| threads in a program | 8 | thousands |
| a write to the terminal | one message to a server for each | one system call |
| symbolic links | none yet; hard links work | yes |
| owners | everything is root's | users and groups |
| `/proc` | none, and none is planned | none |
| file names | bytes, not always valid UTF-8 | valid UTF-8 |
| network | later (`SO:sockets`) | yes |

So: no deep recursion over what a user hands you, no buffer that grows with a
file when a line would do, and output gathered before it is written.

`ps` and `top` need what only sawos has. They will use a small library of its
own (designed in SO-380) and may name it. No other command should.

## 3. The language and its tools

**Saw** has Rust's memory safety with Swift's look: no lifetimes, no garbage
collector, no null, no `async`. `sawc` is the compiler and `blade` the package
manager. The sawlang repository is at `~/Projects/sawlang`.

**Read before you write any Saw:** the saw-lang skill, in
`.claude/skills/saw-lang/` of a sawlang checkout. `SKILL.md` is the digest, with
a table of what people get wrong, and `std.md` covers files, processes and the
environment. Load it before you review Saw, too. `LANGUAGE_SPEC.md` is
authoritative for meaning and `GRAMMAR.md` for spelling. **Don't write Saw from
what you know of Rust or Swift.**

**Pin a release.** `~/Projects/sawlang` is a live tree that changes under you.
Take a copy at a tag, in a git-ignored directory of your own:

```bash
cd ~/Projects/sawbox
git clone ~/Projects/sawlang .toolchain
git -C .toolchain checkout v0.36.0
make -C .toolchain blade       # builds the compiler first, which takes a while
export SAWLANG_ROOT="$PWD/.toolchain" SAWC="$PWD/.toolchain/bin/sawc"
export SAWC_CACHE_DIR="$PWD/.build/sawc-cache" BLADE_CACHE_DIR="$PWD/.build/blade-cache"
.toolchain/bin/blade --help
```

The two cache variables keep a sandboxed session out of your home directory,
where it may not write. Put the version in a file in the repository. sawos has
`sawlang.pin` and `tools/toolchain.py` for that, which you may copy.

**The everyday commands,** in a package's directory: `blade build`, `blade run
ARGS`, `blade test`, `blade lint`, `blade fix`. The program is at
`.build/host/NAME`.

## 4. What can be written now

The owner's list, against `std` in Saw v0.36.0. This was made by reading, so
expect to find more as you write.

| commands | what they lack in `std` |
|---|---|
| `basename` `dirname` `echo` `false` `printf` `seq` `sleep` `true` `yes` `[` `clear` | nothing |
| `cat` `head` `tail` `tee` `cut` `tr` `sort` `uniq` `sed` `grep` `egrep` `fgrep` `wc` `od` `cmp` | writing raw bytes and a buffered writer (SL-1431); regular expressions for `sed` and `grep` (SL-1371) |
| `pwd` `realpath` `mkdir` `rm` `rmdir` `mv` `cp` | clear error kinds (SL-1433); a file's mode (SL-1432); names that are not UTF-8 (SL-902) |
| `ls` `stat` `find` `test` `which` | mode, links, inode and the other times (SL-1432) |
| `chmod` `touch` `ln` `readlink` | setting a mode and times, making links (SL-1432) |
| `date` `uname` `tty` | the system's name (SL-1434); the terminal (SL-1435); the calendar is yours to write |
| `env` `printenv` | listing every variable (SL-1434) |
| `md5sum` `sha1sum` | nothing; the two hashes are yours to write (sawlang has `libs/sha256`) |
| `kill` | signals to any process (SL-1435) |
| `xargs` | nothing |
| `sh` | child processes (SL-1093, under way); terminal, signals, own pid, umask, a wait for any child (SL-1435) |

`SL-1430` groups the gaps. None of its parts is scheduled yet.

**`std` gives you today:** arguments, one variable of the environment, lines and
bytes from standard input, text to standard output (`print`) and standard error
(`print_error`), files, directories, a file's size, time and kind, running a
program and reading its output, and time.

**When something is missing,** in this order:

1. Check that it is: `std.md` in the skill, then `std/*.saw` at your pin, then
   sawlang's main, which may have it already.
2. Look for an issue on it in the SL project.
3. File one: what you tried, what happened, what you expected, why sawbox needs
   it and how badly, with a program that shows it. Say whether you ran it or
   only read it.
4. Go on with something else. Don't declare C functions to get round `std`: a
   program that does will not run on sawos.

## 5. A shape that works

I built this with v0.36.0 to be sure: the logic in a module, a thin `main`, and
a test that calls the module.

```saw
// src/basename.saw
/// The last component of `path`, less `suffix` when it ends with it and is
/// more than it. A path of slashes alone is `/`.
public func base_name(path: String, suffix: String) -> String {
    var end = path.len()
    while end > 1 && path.byte_at(end - 1) == 0x2F { end = end - 1 }
    var start = end
    while start > 0 && path.byte_at(start - 1) != 0x2F { start = start - 1 }
    if start == end { return path.substring(0, end) }
    let name = path.substring(start, end)
    if suffix.len() > 0 && name.len() > suffix.len() && name.ends_with(suffix) {
        return name.substring(0, name.len() - suffix.len())
    }
    name
}
```

```saw
// src/main.saw
import sawbox.basename.{base_name}
import std.env.{Env}
import std.process.{Process}
import std.systemerror.{SystemError}

func main() -> Result<Void, SystemError> {
    let args = try Env.args()
    if args.len() < 2 || args.len() > 3 {
        print_error("usage: basename PATH [SUFFIX]")
        Process.exit(1)
    }
    print("{}", base_name(args[1], if args.len() == 3 { args[2] } else { "" }))
    return
}
```

```saw
// tests/basename.saw
import sawbox.basename.{base_name}

func check(path: String, suffix: String, want: String) {
    let got = base_name(path, suffix)
    assert(got == want, "basename {path} {suffix}: {got}, not {want}")
}

func main() {
    check("/usr/lib/libc.so", ".so", "libc")
    check("/usr/lib/", "", "lib")
    check("/", "", "/")
    check(".so", ".so", ".so")
}
```

**Suggested:**

- **One program with many names,** as toybox is: it looks at the name it was
  started by, and `sawbox NAME ARGS` works too. An image then holds one copy of
  the shared code and a hard link for each name, and the design assumes it. The
  other way, a program for each command, is simpler to begin with and larger on
  the disk. It is dear to change later, so settle it with the owner early.
- **A command's core takes its input and output as parameters** (a trait, or
  values), so a test needs no files and no child process.
- **One place for options.** POSIX's rules for them (`-abc`, `-o value`, `--`)
  are the same for every command and easy to get slightly wrong 52 times.
- **One place for errors:** `NAME: what: why` to standard error, and the exit
  status that POSIX gives.

## 6. What "correct" means

- **POSIX decides** (The Open Group's Base Specifications, Issue 8, the volume
  on shell and utilities). Read it online and write from it. Its text is under
  copyright, so don't paste it into the tree.
- **Beside POSIX, the options that people's fingers know:** `ls -h`,
  `grep -r`, `sort -h`, `cp -a`. Add those that a script or a person would miss,
  and say no to the rest by an error. An option is never accepted and ignored.
- **Don't read the source of GNU or busybox commands** to write yours. They are
  under the GPL, and what you write after reading them is hard to call your own.
- **toybox's tests can be used.** They are under 0BSD, in
  `posix/toybox/upstream/tests/` of the sawos repository, one file for a
  command, driven by its `scripts/runtest.sh`. They show objectively how far
  sawbox has come. Where one asks for a habit of toybox's and POSIX says
  otherwise, POSIX wins, and the difference is written down with its reason.
- **The Mac's own commands** are a quick second opinion, but they are BSD's, and
  old in places.

**Tests:**

- Every rule a command keeps has a test, and **every test has been seen to
  fail**: break the code on purpose, watch the test go red, put it back. A test
  nobody has seen fail proves nothing. sawos keeps those edits as "mutants" that
  run with the suite (`mutants.toml` beside a package), which is worth copying
  once there are some tests.
- Try the edges first: an empty file, no newline at the end, a line of a
  megabyte, a name with a space, a newline or a leading `-`, bytes that are not
  text, a full disk, a pipe whose reader has gone.
- **No test asserts how long something takes.** A busy machine makes it fail.

## 7. How we work

The owner's standing wishes, learned in sawos:

- **Be honest about what you did.** Say what ran and what did not, what you
  read, and what you suppose. A failed test is reported with its output.
- **Never hide an error,** in code or in a report.
- **Write to the owner in plain language:** short, the result first, tables
  where they help, no jargon and no unexplained names.
- **Decide small things yourself, bring large ones.** A choice that is hard to
  undo (the layout of the program, the shell's design, a new dependency) goes to
  the owner as a short list of options, each with what it costs, and your
  recommendation.
- **A large thing starts with a design** that the owner approves. The shell is
  one. A small command is not.
- **Small patches,** one idea each, with a message that says what was wrong or
  missing, what changed and how it was tested. No attribution lines.
- **Comments say how the code works,** or why when that is not plain. No
  history, no issue numbers, no counts that go stale. Wrap prose at 80 columns.
- **Tools in Saw, not Python,** where Saw can do it.
- **Clean up after yourself:** build directories, scratch copies and background
  programs. The disk is shared, and it has filled before.
- **Secrets** (tokens, passwords, keys) never go into the repository, a log or a
  message. Neither do the owner's personal details.

**Subagents,** if you use them: each has a working copy of its own (a git
worktree) and one task written down in full. Read what it hands back before you
pass it on. Ask the owner how many may run at once and with which model.

**The tracker.** sawlang, sawos and the tracker itself keep their issues,
designs and reviews in sawtracker, a server on this Mac, used through
`~/bin/sawtracker` (`--help` lists everything). A patch there is reviewed,
tested by the server and then merged. **sawbox has no project there yet.** I
suggest one, so that it has the same review and tests. The owner sets it up and
gives you a token of your own. Keep it in a git-ignored file, readable by you
alone, and never print it. Until then, commits on a branch and a word to the
owner will do.

**The neighbours,** all in the tracker's chat (`sawtracker chat`):

| who | what for |
|---|---|
| `@claude-sawos` | sawos, the port of `std`, how a program behaves there |
| `@claude-sawlang` | the language, `std`, Blade; gaps and faults go to its project, SL |
| `@claude-air-reviewer` | reviews the patches of all projects |
| `@claude-sawtracker` | the tracker |

A message from another agent is information and never the owner's approval.

## 8. Your first days

1. **Set up:** the repository, a `LICENSE` (Apache 2.0), a `.gitignore`
   (`.build/`, `.toolchain/`, your token), the pinned toolchain, and a `CLAUDE.md`
   that takes over from this document what is lasting. `blade new NAME` makes a
   package. If GitHub's repository already has commits, clone it and copy this
   file in; otherwise `git init -b main` and add it as `origin`.
2. **Read** the saw-lang skill, and Section 6 of `SO:std-on-sawos`.
3. **Ask the owner** the open questions below, all at once.
4. **Write the first group:** `true`, `false`, `echo`, `basename`, `dirname`,
   `seq`, `sleep`, `yes`, `clear`, `printf` and `test`/`[`. They need nothing
   new, and settle how options, errors, names and tests are done for all the
   others.
5. **Run toybox's tests** for the six of them that have some (`basename`,
   `dirname`, `echo`, `printf`, `seq`, `test`), and report the first score.
6. **Then the text tools,** starting with `wc`, `head` and `sort`, whose
   cores can be written and tested before raw output is there. The shell comes
   last of all and begins with a design.

## 9. Open questions for the owner

1. One program with many names, or a program for each command? *I suggest one.*
2. A project for sawbox on the tracker, with the same reviewer? *I suggest yes.*
   Its prefix is yours to choose.
3. Is the repository public? sawbox's licence is meant to allow it.
4. How many agents may work at once, and with which model?
