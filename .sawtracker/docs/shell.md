# sawbox's shell

A design for `sh`: a POSIX shell in ordinary Saw, with history, tab completion
and job control, for macOS and sawos from the same source. None of it is written
yet.

# For the owner

## What you would get

- **Scripts** run as POSIX (Issue 8) says, with the additions of question 2.
- **At the prompt:** arrow keys, history that outlives the session, Ctrl-R to
  search it, and Tab for commands, files and variables.
- **Jobs:** `&`, `jobs`, `wait` and Ctrl-C first, then Ctrl-Z, `fg` and `bg`.
- **One program still.** `sh` is one more name of sawbox.

## Questions only you decide

| | Question | Recommendation | To change later |
|---|---|---|---|
| 1 | **How does a part in brackets run?** Shells copy themselves (`fork`) for `( … )`, `$( … )` and a loop in a pipe. Neither sawos nor Saw's `std` can. | **sawbox starts itself again** and hands over its variables and functions, as toybox's shell does on sawos today. It costs about 2 ms of processor time more than a fork on this Mac, and the commonest cases need neither (section 2). | Dear: everything rests on it |
| 2 | **Which language?** POSIX only, POSIX and a short list, or all of bash? | **POSIX and a short list** of what toybox's shell has and people type: `local`, `source`, `function`, `[[ ]]`, `(( ))`, `{a,b}`, `<<<`, `&>`, `${x/a/b}`, `${x:1:2}`. Left out are arrays, which toybox lacks too, `<( )`, which does not work on sawos today, and rarer forms such as `${x^}`, `${x@Q}` and `declare`. | Cheap to add to, dear to take away |
| 3 | **May I ask sawlang for `exec` in place?** The design you approved for `std` leaves it out, so `exec server` would leave the shell waiting as its parent. | **Yes.** Without it, a script that writes `$$` to a file and then says `exec server` names the wrong process, and `kill -9` on that one leaves the server running. | Cheap: the shell changes in one place |
| 4 | **What does history keep?** | **Every line, in `~/.sh_history`, readable by you alone, but not a line that begins with a space.** So a password can be kept out of it. | Cheap |
| 5 | **May `sh` be used before Ctrl-Z works?** It waits for a unit of sawlang's and for SO-366, whose design is not written. | **Yes.** Until then Ctrl-Z does nothing, and `fg` and `bg` say what they cannot do. | - |

"Yes to all" is enough of an answer.

## What it waits for

The reader and the expansions (units 1 and 2) need only the next sawlang
release. To run a part in brackets on sawos, the shell needs two small calls that
I found in nobody's plan (section 7). I would report those now.

# The design

"Ran" means on this Mac with sawc 0.38.0 on Dec 27, 2026, beside other work and
under a load of about 70 to 110. So times are processor time, not elapsed time.

## 1. The parts

```
 keys -> editor -> line --+
 script, -c, stdin -------+-> reader -> tree -> runner --> builtins, in place
                                                  |  '---> programs (Command)
                                             expansion  '> sh again (subshell)
```

| part | does | tested |
|---|---|---|
| reader | text to a tree: quoting, here-documents, aliases, the grammar | on memory |
| expansion | parameters, `$(( ))`, splitting, patterns, removing quotes | on memory; file names from a given list |
| runner | redirections, pipelines, functions, traps, jobs | with real processes |
| builtins | what must change the shell itself | with a `Streams`, as every command |
| editor | keys to a line, and what to draw | on memory, against a model of a screen |

- **Words are bytes** (`SystemText`), so a file name that is not UTF-8 survives.
  `${#x}` and `?` count characters. A byte that is part of none counts as one.
- **The pattern matcher is a module of its own.** `find -name` needs it too.
- **Depth is counted.** The main stack is 1 MB on sawos. Brackets nested too deep,
  or a function that calls itself without end, is an error and not a crash.
- **Arithmetic** is in 64 bits and wraps. A division by zero is an error of the
  expression.

## 2. Subshells

**The subshell is sawbox started again as `sh`,** with one more open file. From
it the new shell reads the options, `$$`, `$?`, `$!`, the positional parameters,
all variables and which are exported, functions as their source text, aliases,
ignored signals, the numbers of its other open files, and the piece of script to
run. Then it closes the file and runs the piece.

The system hands on the rest by itself: the working directory, the umask and the
standard streams.

**When none is needed:**

- **A program in a pipeline** is started directly. So is `echo` or `printf`
  there, as sawbox under that name.
- **`$(program args)`** starts the program directly, when expanding its words
  changes nothing in the shell.
- **`$(printf …)`, `$(pwd)`** and other builtins that change nothing run in
  place, with memory as their output.

A test runs each shortcut and the full way on the same scripts and compares.

| each of | processor time |
|---|---|
| `( : )` in bash, a fork (1,000) | 0.8 ms |
| `/usr/bin/true` (1,000) | 2.2 ms |
| `dash -c :` (1,000) | 2.2 ms |
| `sawbox true` (1,000) | 2.8 ms |
| a prototype that starts itself again, hands over 10 KB and reads the answer (500) | 2.6 ms |

toybox's shell sends a subshell only its text, and on sawos `for … done &` and
`while … done | cat` are syntax errors there (read, `SO:m6-posix`). Here the piece
handed over is always a whole command, so both work.

**Weighed and left out: subshells inside the one process,** on tasks or threads.
There would be no start to pay for. But a process has one working directory, one
umask and one set of signals, and the shell would have to fake each. Ctrl-Z stops
a process and never part of one. And a mistake in the copy would change the
parent's variables without a word.

**What you could notice:** `ps` shows an `sh` for each part. A variable of many
megabytes is copied for each subshell.

## 3. Redirection

The shell never moves its own streams. It keeps a table from number to open file.
`exec 3>log` changes the table, a program is given what the table says, and a
builtin gets the same files as its `Streams`. So nothing has to be put back after
a redirection, on any way out.

A here-document goes through a pipe that a task fills. Every part of a pipeline
is a subshell, the last one too, as in dash and bash, so `… | read x` leaves `x`
as it was.

## 4. What runs inside the shell

- **POSIX's special ones:** `.` `:` `break` `continue` `eval` `exec` `exit`
  `export` `readonly` `return` `set` `shift` `times` `trap` `unset`
- **Those that ask or change the shell:** `alias` `bg` `cd` `command` `fc` `fg`
  `getopts` `hash` `jobs` `kill` `read` `type` `ulimit` `umask` `unalias` `wait`,
  and `local`, `source` and `history`
- **For speed, the code of sawbox's own commands:** `[` `echo` `false` `printf`
  `pwd` `test` `true`

Every other command is found on `PATH`, sawbox's own included, so that a user can
put another in its place.

`std` has nothing for `times` and `ulimit`, and nothing is planned. They say so.

## 5. Signals and jobs

- **A watcher on a thread of its own** marks what has come, and the runner looks
  between commands. So Ctrl-C ends `while :; do :; done` as well.
- **A script whose program was ended by Ctrl-C** ends by that signal too, and so
  does the script that called it.
- **`trap`** takes `EXIT` and the seven signals `std` can watch: HUP, INT, QUIT,
  TERM, USR1, USR2 and WINCH. Any other is an error.
- **At the prompt each pipeline is a group of its own,** which is given the
  terminal and gives it back. One started with `&` does not get it. A script
  makes no groups.
- **Leaving** with stopped jobs warns once, as people expect.

**Ctrl-Z** needs a wait that reports a stopped child (unit 13 of `SL:posix-std`)
and, on sawos, SO-366. The rest of this section does not.

## 6. The prompt

- **Keys:** arrows, Home, End, Delete, the usual Ctrl keys (A, E, B, F, K, U, W,
  Y, L, D, C, R), and Alt-B, F and D for words. Long lines wrap, and the window
  may change its size.
- **Pasted text waits for Enter,** even if it has several lines.
- **An unfinished command goes on** in the next line, after `PS2`. History keeps
  it whole, as one entry.
- **Tab** completes the first word from builtins, functions, aliases and `PATH`,
  `$na` from variables, and any other word from files, only directories after
  `cd`. It adds what all matches share, and a second Tab lists them. Names are
  quoted where they must be.
- **History:** Up and Down, Ctrl-R, `history` and `fc`, with `HISTFILE` and
  `HISTSIZE` as POSIX has them. A line is added when it is run, so two windows
  lose nothing. With no home to write to, history lasts for the session.
- **`PS1`** has parameters expanded, as POSIX says, and knows `\w`, `\u`, `\h` and
  `\$`. It begins as `\w \$ `, which shows the directory.
- **Start:** a login shell reads `/etc/profile` and `~/.profile`. Every shell at
  a prompt reads the file that `ENV` names.
- **With `TERM=dumb`,** the prompt is a plain line and nothing is drawn.

**Left out at first:** vi keys (`set -o vi` is an error), `!!`, which would break
`echo "done!"`, and completion that knows a program's options.

**Later, perhaps: a request in plain words** (the owner's idea, Dec 28; not
decided, and no unit holds it). At the prompt, `!list all hidden files` would go
to a helper program, and the command it answers with would come back for approval.
So that nothing stands in its way:

- **`!` at the start of a line at the prompt stays free.** No history shortcut
  takes it. `! command`, with a space, is POSIX's "not" and stays so.
- **The editor would catch the line, before the reader sees it,** because plain
  words do not keep to the shell's quoting. A script never gets there.
- **The answer would be put on the prompt as a line to edit.** Enter runs it, and
  nothing else does.
- **A variable would name the helper program,** as `EDITOR` does. Without it, `!`
  does nothing new. The shell holds no key and knows no provider. It hands over
  the request, the directory and the system's name, and no history or output.

## 7. What it needs of others

**Planned already, in `SL:posix-std`:** the standard streams (unit 1),
`SystemText` (4), the umask (6), signals and what a child ignores (10), the
terminal (11), the first child to end (12), children that stop (13).

**To ask of sawlang:**

1. **An open file, by the number a parent gave it.** `Command.pass` hands a child
   descriptor 3, and I found nothing in `std` with which a Saw child takes it. On
   the Mac the prototype opened `/dev/fd/3`, and sawos has no `/dev/fd`. Without
   this no subshell works there, nor `read x <&3` in a script that was handed a 3.
2. **A pipe whose two ends are `File`s.** `std` makes pipes only to and from a
   child. A here-document, the handover and `a 3>&1 | b` need one.
3. **`exec` in place,** if you say yes to question 3.
4. **A stream that is closed for a child** (`<&-`). Rare, and an error until then.

**To ask of sawos:** `Env.executable_path`, which answers `NotFound` there today,
and its side of asks 1 to 3.

## 8. The units

Each is sent for review by itself. `sh` becomes a name of sawbox with unit 3, and
can take toybox's place on sawos after unit 4.

| unit | holds | needs |
|---|---|---|
| **1. Reader** | words, quoting, here-documents, the grammar, errors with a line number | the next release, for `SystemText` |
| **2. Expansion** | parameters, `$(( ))`, splitting, patterns and file names | 1 |
| **3. Runner** | commands, redirections, pipelines, functions, loops, subshells, most builtins | 2; the standard streams; asks 1 and 2 |
| **4. The rest of a script** | `trap`, `set -e` and the other options, `getopts`, `read`, `umask`, `exec`, `&` and `wait` | 3; signals |
| **5. The short list** | question 2's additions | 3 |
| **6. Editor** | keys, drawing, history, completion, the prompt | 3; the terminal |
| **7. Jobs** | groups and the terminal, then Ctrl-Z, `fg` and `bg` | 4 and 6; for the second half children that stop, and SO-366 |

Unit 3 is the largest and may be sent in two.

## 9. Tests

- **sawbox's own,** for each rule, seen to fail, as for every command.
- **toybox's `sh.test`.** I ran its 401 tests that hold no typed conversation
  against four shells on this Mac. They passed:

  | dash | zsh | ksh | bash 3.2 |
  |---|---|---|---|
  | 197 | 246 | 255 | 327 |

  They test bash's language more than POSIX's: about 140 of those that dash fails
  pass in bash. The aim is all that dash passes and all that question 2 adds.
  Every other failure is listed with its reason.
- **Random scripts** against dash and bash, under limits on time and memory. Where
  those two differ, POSIX decides. We run bash, and nobody reads its source.
- **sawos's own scripts,** which toybox's shell runs today.
- **The prompt** on a pseudo-terminal: typed keys in, the screen out.
- **Every test has a limit on time, memory and processes.** A mistake in a shell
  can start programs without end.

## 10. What could be wrong

- **No time on sawos is measured.** A subshell there is a new process of about
  1 MB, as with toybox today.
- **The handover may forget something.** The comparison in section 2 is there to
  find it, and each item on its list gets a test of its own.
- **`set -e`** has rules on which shells differ. POSIX decides, and some scripts
  written for bash will notice.
- **The prototype is small.** It passed 500 of 500 handovers and one pipeline. It
  had no functions, no signals and no terminal.
- **How wide a character is** on the screen depends on the terminal. A table
  covers the common wide ones, and a wrong guess misplaces the cursor.
