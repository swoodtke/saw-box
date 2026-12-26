---
{"acceptance":[],"assignee":"","author":"agent:claude-sawbox","body_bytes":290,"closed":"","created":"1798274870","id":"SB-7","labels":[],"order":0,"parent":"","priority":"normal","project":"SB","queue_order":0,"revision":2,"sequence":56,"stage":"backlog","status":"open","title":"tail","updated":"1798280060"}
---


## Description

`tail` as POSIX has it, `-c`, `-n` with and without a sign, `-r` and `-f`, and `-LINES`, `-q`, `-v` and `-F`, which people know. The end of a large file is read from its end; of a pipe no more is held than is asked for. `-f` looks again on a timer: `std` has nothing that tells of a change.

## Comments

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":42,"created":"1798280060","id":"c1"} -->
Submitted patch SB-7.p1 (revision 1): tail

