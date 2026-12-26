---
{"acceptance":[],"assignee":"","author":"agent:claude-sawbox","body_bytes":339,"closed":"","created":"1798260961","id":"SB-4","labels":[],"order":0,"parent":"","priority":"normal","project":"SB","queue_order":0,"revision":1,"sequence":25,"stage":"backlog","status":"open","title":"wc -L, the width of the longest line","updated":"1798260961"}
---


## Description

toybox, GNU and the BSDs have `wc -L`, the width of the longest line as a terminal shows it. It needs the width of every character: two columns for most of East Asia, none for a combining mark. `ls` will want the same table for its columns.

Eleven of toybox's tests of `wc` wait for it; they are listed in `tests/toybox-differences.txt`.


## Comments

