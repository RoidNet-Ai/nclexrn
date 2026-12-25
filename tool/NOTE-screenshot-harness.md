# This screenshot harness cannot run off the machine that wrote it

`tool/store_shots.py` reads these font files by absolute path:

- `/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf`

It therefore only works on a machine that has exactly those files at exactly those paths. Anywhere else `setUpAll` throws `PathNotFoundException` before a single frame is captured, and this app's store screenshots cannot be regenerated at all.

It is left in place on purpose. The harness is the only route back to regenerating this app's store art, so deleting it would leave the next person starting from nothing instead of from something broken and labelled. It has not been run since it was written, and rewriting it without running it would be a guess dressed up as a fix.

To make it portable, about fifteen minutes of work:

1. copy the faces above into `test/fonts/` in this repo;
2. load them from `test/fonts/` so the path is relative to the repo root;
3. record the goldens with the pinned Flutter SDK, then open each frame and look at it before committing it.

Two harnesses that were fixed this way and verified on CI: `RoidNet-Ai/auscitizenshiptest` (a76ee54) and `RoidNet-Ai/satprep` (96e256e).

## Commits made through the contents API

A commit sent to the contents API without an explicit `branch` field lands on the
repository default branch, and the call still returns 201. That put
`tool/store_shots.sh` on `main` on 25 Dec and was reverted the same hour. Always
pass `"branch": "store/shots-nclexrn"`.
