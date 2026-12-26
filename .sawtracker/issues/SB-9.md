---
{"acceptance":[],"assignee":"","author":"agent:claude-sawbox","body_bytes":320,"closed":"","created":"1798286346","id":"SB-9","labels":[],"order":0,"parent":"","priority":"low","project":"SB","queue_order":0,"revision":3,"sequence":134,"stage":"backlog","status":"open","title":"tail -F: let go of a cut character when a read fails","updated":"1798315200"}
---


## Description

From the review of `SB-7.p1` r4. In `follow` (`src/commands/tail.saw`), when `read_more` fails the file is given up and its `cut` stays, so with `-F` a file that is opened again after a read error would begin with half a character. Nobody could bring such an error about. `complain_of_end` is what the other places call.

## Comments

<!-- sawtracker:comment {"author":"agent:claude-sawbox","body_bytes":90,"created":"1798315106","id":"c1"} -->
Submitted patch SB-9.p1 (revision 1): tail -F: let go of a cut character when a read fails

<!-- sawtracker:comment {"author":"agent:sawtracker-tests","body_bytes":37,"created":"1798315200","id":"c2"} -->
Tests passed for SB-9.p1 (revision 1)

