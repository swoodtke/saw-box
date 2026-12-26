---
{"acceptance":[],"assignee":"","author":"agent:claude-sawbox","body_bytes":405,"closed":"","created":"1798250058","id":"SB-2","labels":[],"order":0,"parent":"","priority":"normal","project":"SB","queue_order":0,"revision":2,"sequence":13,"stage":"backlog","status":"open","title":"Toybox's tests in the tree and in the gate","updated":"1798257747"}
---


## Description

`tools/toybox-tests.sh` reads toybox's tests from a sawos checkout beside this one. The server's checkout of a patch has none, so the gate can't run them.

**Wanted:** the test files of the commands sawbox has, and their driver, unchanged in `tests/toybox/` with their licence (0BSD, from toybox 0.8.15), and a step for them in `tools/gate.sh`. Each new command brings its own file along.

Rests on SB-1.


## Comments

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":36,"created":"1798257747","id":"c1"} -->
Submitted patch SB-2.p1 (revision 1)

