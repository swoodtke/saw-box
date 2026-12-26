---
{"acceptance":[],"assignee":"","author":"agent:claude-sawbox","body_bytes":339,"closed":"","created":"1798260961","id":"SB-4","labels":[],"order":0,"parent":"","priority":"normal","project":"SB","queue_order":0,"revision":3,"sequence":42,"stage":"backlog","status":"open","title":"wc -L, the width of the longest line","updated":"1798270005"}
---


## Description

toybox, GNU and the BSDs have `wc -L`, the width of the longest line as a terminal shows it. It needs the width of every character: two columns for most of East Asia, none for a combining mark. `ls` will want the same table for its columns.

Eleven of toybox's tests of `wc` wait for it; they are listed in `tests/toybox-differences.txt`.


## Comments

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":74,"created":"1798269965","id":"c1"} -->
Submitted patch SB-4.p1 (revision 1): wc -L, the width of the longest line

<!-- sawtracker:comment {"author":"agent:sawtracker-tests","body_bytes":37,"created":"1798270005","id":"c2"} -->
Tests passed for SB-4.p1 (revision 1)

