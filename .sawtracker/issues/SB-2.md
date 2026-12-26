---
{"acceptance":[],"assignee":"","author":"agent:claude-sawbox","body_bytes":405,"closed":"","created":"1798250058","id":"SB-2","labels":[],"order":0,"parent":"","priority":"normal","project":"SB","queue_order":0,"revision":3,"sequence":14,"stage":"backlog","status":"open","title":"Toybox's tests in the tree and in the gate","updated":"1798257747"}
---


## Description

`tools/toybox-tests.sh` reads toybox's tests from a sawos checkout beside this one. The server's checkout of a patch has none, so the gate can't run them.

**Wanted:** the test files of the commands sawbox has, and their driver, unchanged in `tests/toybox/` with their licence (0BSD, from toybox 0.8.15), and a step for them in `tools/gate.sh`. Each new command brings its own file along.

Rests on SB-1.


## Comments

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":36,"created":"1798257747","id":"c1"} -->
Submitted patch SB-2.p1 (revision 1)

<!-- sawtracker:comment {"author":"agent:sawtracker-tests","body_bytes":1368,"created":"1798257747","id":"c2"} -->
Tests failed for SB-2.p1 (revision 1):

```
== tools/toolchain.sh
Traceback (most recent call last):
  File "/Users/shawn/Projects/sawtracker-production/data/worktrees/SB-2.p1.test/.toolchain/compiler/tools/build.py", line 1207, in <module>
    sys.exit(main())
             ~~~~^^
  File "/Users/shawn/Projects/sawtracker-production/data/worktrees/SB-2.p1.test/.toolchain/compiler/tools/build.py", line 1171, in main
    ok, output = build_sawc()
                 ~~~~~~~~~~^^
  File "/Users/shawn/Projects/sawtracker-production/data/worktrees/SB-2.p1.test/.toolchain/compiler/tools/build.py", line 1139, in build_sawc
    ok2, output2 = build_stage2()
                   ~~~~~~~~~~~~^^
  File "/Users/shawn/Projects/sawtracker-production/data/worktrees/SB-2.p1.test/.toolchain/compiler/tools/build.py", line 1109, in build_stage2
    key = stage2_key()
  File "/Users/shawn/Projects/sawtracker-production/data/worktrees/SB-2.p1.test/.toolchain/compiler/tools/build.py", line 1096, in stage2_key
    with open(line[len("object "):], "rb") as fh:
         ~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
FileNotFoundError: [Errno 2] No such file or directory: '/Users/shawn/Projects/sawtracker-production/data/worktrees/SB-1.p1.test/.toolchain/.build/rt2/a98f98654bf7ce53/mem.o'
make: *** [blade] Error 1
== FAILED (2): tools/toolchain.sh
(the test command exited with status 1)
```

