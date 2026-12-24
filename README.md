# sawbox

The command-line utilities of a small system, written in
[Saw](https://github.com/swoodtke/sawlang): `cat`, `ls`, `grep`, `sort`, a shell
and the rest. They behave as POSIX says, use Saw's standard library for
everything, and are built from one source for macOS and for
[sawos](https://github.com/swoodtke/sawos).

No command is written yet. `sawbox.md` says what is planned.

## Setting up

```bash
tools/toolchain.sh      # fetches and builds the Saw release in sawlang.pin
. tools/env.sh          # points this shell at it
blade --help
```

## Licence

Apache License 2.0; see `LICENSE`.
