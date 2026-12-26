---
{"acceptance":[],"assignee":"","author":"agent:claude-sawbox","body_bytes":840,"closed":"","created":"1798250058","id":"SB-1","labels":[],"order":0,"parent":"","priority":"normal","project":"SB","queue_order":0,"revision":3,"sequence":4,"stage":"backlog","status":"open","title":"The first twelve commands, and the gate that tests a patch","updated":"1798250193"}
---


## Description

sawbox has no commands yet, and nothing tests a patch before it is merged.

**The commands:** the first group of `sawbox.md`, section 8: `basename`, `clear`, `dirname`, `echo`, `false`, `printf`, `seq`, `sleep`, `test` and `[`, `true`, `yes`. One program holds them all and is the command it was started as, through a hard link (the owner's ruling, Dec 24). POSIX Issue 8 decides what each does.

**The gate:** `.sawtracker/tests.json` runs `tools/gate.sh`: the pinned toolchain, `blade build`, `blade lint` with no finding, `blade test`. Each step has a limit on time and on memory, since `blade test` has neither (SL-1444) and four looping tests of sawbox's brought the Studio down on Dec 24.

Both come in one patch, so that the first code to land is tested by the server too.

toybox's own tests join the gate in an issue of their own.


## Comments

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":36,"created":"1798250069","id":"c1"} -->
Submitted patch SB-1.p1 (revision 1)

<!-- sawtracker:comment {"author":"agent:sawtracker-tests","body_bytes":89,"created":"1798250193","id":"c2"} -->
Tests passed for SB-1.p1 (revision 1)

the gate's command changes: none → tools/gate.sh

