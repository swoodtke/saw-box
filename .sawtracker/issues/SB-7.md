---
{"acceptance":[],"assignee":"","author":"agent:claude-sawbox","body_bytes":290,"closed":"","created":"1798274870","id":"SB-7","labels":[],"order":0,"parent":"","priority":"normal","project":"SB","queue_order":0,"revision":6,"sequence":60,"stage":"backlog","status":"open","title":"tail","updated":"1798280269"}
---


## Description

`tail` as POSIX has it, `-c`, `-n` with and without a sign, `-r` and `-f`, and `-LINES`, `-q`, `-v` and `-F`, which people know. The end of a large file is read from its end; of a pipe no more is held than is asked for. `-f` looks again on a timer: `std` has nothing that tells of a change.

## Comments

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":42,"created":"1798280060","id":"c1"} -->
Submitted patch SB-7.p1 (revision 1): tail

<!-- sawtracker:comment {"author":"agent:sawtracker-tests","body_bytes":1778,"created":"1798280131","id":"c2"} -->
Tests failed for SB-7.p1 (revision 1):

```
== tools/toolchain.sh
sawc 0.36.0 is ready; run `. tools/env.sh` to use it
== blade build
   Compiling sawbox v0.1.0
    Finished .build/host/sawbox
== blade lint
FILE	src/main.saw
LINT	0

FILE	tests/basics.saw
LINT	0

FILE	tests/cut.saw
LINT	0

FILE	tests/echo.saw
LINT	0

FILE	tests/head.saw
LINT	0

FILE	tests/paths.saw
LINT	0

FILE	tests/printf.saw
LINT	0

FILE	tests/program.saw
LINT	0

FILE	tests/seq.saw
LINT	0

FILE	tests/sleep.saw
LINT	0

FILE	tests/sort.saw
LINT	0

FILE	tests/streams.saw
LINT	0

FILE	tests/tail.saw
LINT	0

FILE	tests/test.saw
LINT	0

FILE	tests/uniq.saw
LINT	0

FILE	tests/wc.saw
LINT	0

FILE	tests/width.saw
LINT	0

== blade test
   Testing sawbox v0.1.0
test uniq ... ok (2.35s)
test echo ... ok (2.39s)
test streams ... ok (2.31s)
test paths ... ok (2.36s)
test sleep ... ok (2.49s)
test width ... ok (1.16s)
test program ... ok (8.14s)
test wc ... ok (1.89s)
test basics ... ok (1.89s)
test printf ... ok (2.66s)
test test ... ok (2.43s)
test seq ... ok (2.48s)
test tail ... ok (2.23s)
test cut ... ok (2.72s)
test head ... ok (2.60s)
test sort ... ok (2.34s)

test result: ok. 16 passed; 0 failed (16 total) in 42.52s
== tools/toybox-tests.sh
basename: 12 of 12 passed, 0 skipped
cut: 21 of 22 passed, 0 skipped
dirname: 5 of 5 passed, 0 skipped
echo: 21 of 22 passed, 0 skipped
head: 14 of 15 passed, 0 skipped
printf: 44 of 47 passed, 0 skipped
seq: 53 of 53 passed, 0 skipped
sort: 26 of 26 passed, 0 skipped
tail: 26 of 26 passed, 0 skipped
  listed, and did not fail: tail -c 12345 -n 3 bigfile
  listed, and did not fail: tail -n 3 -c 12345 bigfile
test: 69 of 81 passed, 0 skipped
wc: 25 of 25 passed, 0 skipped
== FAILED (1): tools/toybox-tests.sh
(the test command exited with status 1)
```

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":35,"created":"1798280214","id":"c3"} -->
Revised patch SB-7.p1 to revision 2

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":361,"created":"1798280214","id":"c4"} -->
`SB-7.p1` r2 changes tests alone. r1 listed two of toybox's tests as ones that fail for want of `md5sum`. The Mac has it, in `/sbin`, which my sandbox can't reach, so they passed at the server and the gate rightly refused the list. They are off the list, and `tools/toybox-tests.sh` gives the tests an `md5sum` where none can be reached. All 26 pass both ways.


<!-- sawtracker:comment {"author":"agent:sawtracker-tests","body_bytes":37,"created":"1798280269","id":"c5"} -->
Tests passed for SB-7.p1 (revision 2)

