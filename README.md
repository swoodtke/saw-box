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

- `tail -f` looks for more ten times a second, since nothing tells it of a
  change. `tail -F` notices a new file of the same size only when it grows.
- `cat FILE >>FILE` never ends: that the two are one file can't be told.
- `find` knows users and groups by their numbers alone, so it has no `-nouser` and
  no `-nogroup`, and it finds nothing in a path longer than the system takes.
- `find -L` has no `-delete`, which could take files outside the tree.
- `grep` has no back-references, such as `\(a\)\1`.
- `ls -l` shows the numbers of a file's owner and group, since nothing gives their
  names. A terminal's width is what `COLUMNS` says, or else 80.
- `cp -R` copies no pipe and no device, nor does `mv` take one to another file
  system, since `std` can't make one.
- `cp -a` and `cp -p` leave out extended attributes and access lists, such as a
  Finder tag or a capability, and `mv` to another file system loses them.
- `date` can't set the clock, and takes no format that is not UTF-8 text.
- `rm` and `mv` don't ask before they remove or replace a file that is
  write-protected, as they should at a terminal.
- `rm -r` and `chmod -R` in a directory where others may write are not safe from
  them: a directory can't be held while its files are changed, so a link put in
  the place of one at the right moment is followed. Nor can `rm -r` remove a tree
  in which a path gets longer than the system takes, 1,024 bytes on macOS.
- `test` can't tell who runs it, so `-O` and `-G` are errors, nor whether a
  descriptor above 2 is a terminal.

## Licence

Apache License 2.0; see `LICENSE`. toybox's tests in `tests/toybox` have a
licence of their own (0BSD), and so has the data from Unicode in `src/width.saw`
(`LICENSES/Unicode.txt`).
