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

## On sawos

```bash
. tools/env.sh
python3 tools/sawos.py run shell-arm64      # a shell on sawos, in QEMU
python3 tools/sawos.py test sawbox-arm64    # the same, for the cases of checks/
```

Each fetches the sawos of `sawos.pin`, builds an image with every command in `/bin`,
and boots it. In the shell `exit` ends the emulator, and no file outlives it. It needs Python 3.11 and `qemu-system-aarch64`.
There are no symbolic links on sawos, so `ln -s` says that it can't.

Another project gets sawbox into an image of its own by naming it in
`products.toml`, beside its `sawos.pin`:

```toml
[sawbox]
url = "https://github.com/swoodtke/saw-box.git"
sha = "<the commit to use>"
```

and including `images/sawbox.toml`, which has the program and its links. `skip`
leaves out what the image has of its own:

```toml
[archive]
include = [ { file = "sawbox:images/sawbox.toml", skip = ["/bin/kill"] } ]
```

sawbox's `sawlang.pin` and that of the project's sawos have to name one release.

## Text

Text is UTF-8, whatever `LANG` says. Its order is that of the characters'
numbers, and capitals, small letters and the classes of `tr`, such as
`[:alpha:]`, are those of ASCII: as in POSIX's own locale.

On the last line `sed`'s `N` drops what it holds, as POSIX says and macOS does;
Linux writes it. `$!N` does the same everywhere. In a set, such as `[^\n]`, a
backslash is a backslash and the `n` a letter, as POSIX says and macOS does;
Linux takes the two for a newline.

## The shell

`sh` runs scripts as POSIX says, and knows what people type from bash: `local`,
`source`, `function f`, `[[ … ]]` with `=~`, `((…))`, `{a,b}`, `{1..5}`, `<<<`,
`&>`, `${x:1:2}` and `${x/a/b}`. By POSIX `a &>f` is something else, `a &` and then
`>f`. There are no arrays, so `=~` answers yes or no and keeps no groups.

`( … )`, `$( … )` and the parts of a pipeline are other shells: sawbox starts itself
again and hands over all that the shell knows. In `ps` each is an `sh`. An error in
one names the line where it began.

`times` and `ulimit` are missing, and so are the options of `set` but for `-aCefmnux`.
A trap can be for `EXIT`, `HUP`, `INT`, `QUIT`, `TERM`, `USR1`, `USR2` and `WINCH`. A
here-document has to reach its last line, or it is an error.

At a prompt a line is edited with the arrow keys and the usual keys with Ctrl and
Alt, Tab completes commands, files and variables, and a paste waits for Enter.
History is in `~/.sh_history`, or where `HISTFILE` says, and only its owner may
read it. Other shells may write that file too, and nothing makes it shorter. A
line that begins with a blank is not kept. `HISTSIZE` says how many lines come
back, and `fc` lists them, edits them or runs them again, but not in a subshell,
which doesn't know them. `PS1` has its parameters
expanded, and knows `\w`, `\W`, `\u`, `\h`, `\$`, `\n`, `\e`, `\a` and `\033`.
Colours need nothing around them, and what else takes no place stands between `\[`
and `\]`. No name and no value can bring anything but a colour. A login shell
reads `/etc/profile` and `~/.profile`, and each at a prompt the file that `ENV`
names.

`set -o vi` gives the prompt the keys of vi, as POSIX has them for `sh`, and
`set -o emacs` the usual ones; the file that `ENV` names is the place for it. `v`
hands the line to `VISUAL`, `EDITOR` or `vi`, and runs what comes back. Two things
differ: `@` does nothing, and `~` turns the letters of ASCII alone. The usual keys
with Ctrl work while text is typed.

`jobs` lists what `&` started, and `%1`, `%+`, `%name` and `%?text` name one for
`wait`, `kill`, `fg` and `bg`. A subshell doesn't know the jobs of its shell. At a
prompt each pipeline is a group of its own, Ctrl-Z stops it, and what is left of the
line goes. `fg` gives it the terminal again, as it had left it. A program that a
signal ends or stops leaves the terminal as it was before, and one that ends by
itself as it likes. `exit` tells of stopped jobs first. A script has no such groups:
`set -m` is for a prompt.

## What it can't do yet

Each of these waits for something in Saw's standard library:

- `tail -F`, and `tail -f` of several files, look for more ten times a second:
  `std` waits for one file alone.
- `sh` can give a program the terminal only when it runs already. On a Mac one that sets
  up the terminal at once, as `stty` does, fails now and then with `Interrupted system
  call`, about once in some hundred starts.
- `sh` leaves `~name`, the home directory of another user, as it is written.
- `find` finds nothing in a path longer than the system takes.
- `find -L` has no `-delete`, which could take files outside the tree.
- `kill` sends nothing to every process at once, `-1`, and signal 0 to one process
  only. Of another user's process, `kill -0` says that it is there.
- `kill` knows the signals by the names that POSIX has, so `INFO`, `EMT` and `IO` of
  a Mac are told by their numbers alone.
- `sed` has no `\U`, `\L`, `\u`, `\l` and `\E` in a replacement.
- `cp -R` copies no pipe and no device, nor does `mv` take one to another file
  system, since `std` can't make one.
- `cp -a` and `cp -p` leave out extended attributes and access lists, such as a
  Finder tag or a capability, and `mv` to another file system loses them.
- `date` can't set the clock, and takes no format that is not UTF-8 text.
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
