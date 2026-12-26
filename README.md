# sawbox

The command-line utilities of a small system, written in
[Saw](https://github.com/swoodtke/sawlang): `cat`, `ls`, `grep`, `sort`, a shell
and the rest. They behave as POSIX says, use Saw's standard library for
everything, and are built from one source for macOS and for
[sawos](https://github.com/swoodtke/sawos).

One program, `sawbox`, is all of them: it is the command it was started as,
through a link of that name, or the one its first argument names. `sawbox` alone
lists what there is so far, and `sawbox.md` says what is planned.

## Setting up

```bash
tools/toolchain.sh      # fetches and builds the Saw release in sawlang.pin
. tools/env.sh          # points this shell at it
blade build             # makes .build/host/sawbox
blade test
tools/links.sh DIR      # puts it in DIR, with a link for each command
```

## Text

Text is UTF-8, whatever `LANG` says. Its order is that of the characters'
numbers, and capitals, small letters and the classes of `tr`, such as
`[:alpha:]`, are those of ASCII: as in POSIX's own locale.

## What it can't do yet

Each of these waits for something in Saw's standard library:

- Output that is not UTF-8 text, such as `printf '\377'`, is an error.
- Output that can't be written, to a full disk or a closed descriptor, ends the
  program with a panic and status 134, where it should be a complaint and 1.
- An argument that is not UTF-8 text is an error, with status 2.
- Standard input is read through `/dev/stdin`. Where there is no such file, it
  is read to its end before a command begins.
- `tail -f` looks for more ten times a second, since nothing tells it of a
  change. `tail -F` notices a new file of the same size only when it grows.
- `cat FILE >>FILE` never ends: that the two are one file can't be told.
- `mkdir` can't set a mode, so `-m` is refused, and `-p` fails under a mask that
  takes the owner's own rights away, such as 377.
- `date` can't set the clock, and knows no part of a second, so it refuses `%N`.
- `rm` and `mv` don't ask before they remove or replace a file that is
  write-protected, as they should at a terminal: neither can be told. `mv` can't
  go from one file system to another.
- `rm -r` in a directory where others may write is not safe from them: a
  directory can't be held while its files are removed, so a link put in its place
  at the right moment is followed. Nor can it remove a tree in which a path gets
  longer than the system takes, which is 1,024 bytes on macOS.
- `xargs` hands on no argument that is not UTF-8 text, and stops at one.
- `test` can't tell a file's mode, owner or kind of device, nor a terminal, nor
  which of two files changed first within a second. It says so, with status 2.

## Licence

Apache License 2.0; see `LICENSE`. toybox's tests in `tests/toybox` have a
licence of their own (0BSD), and so has the data from Unicode in `src/width.saw`
(`LICENSES/Unicode.txt`).
