# Store art notes, 2026-12-22 (iPad pass)

Written after reading the handover in `RoidNet-Ai/musa` `docs/HANDOVER-2026-12-22.md`
and the logs of run `50963073024`. Read this with the handover, not instead of it.

## What is delivered

The phone set stands as delivered (`efbfe4f`): Apple 10 per language at
1290x2796, small 10 at 1179x2556, play/play7/play10 8 each, feature, icon,
header and search. Nothing in this note changes it.

## The iPad set is blocked on a capture, not on composition

The 19 usable tablet captures in run `50963073024` are **not** store frames.
Open `ar_2048x2732_30_exam.png` (or any frame from that artifact) at full size:
the app sits in a window, and under it are the Android navigation bar and the
launcher's app row (Gmail, Photos, Play, YouTube). The activity is windowed over
the launcher, which is the same defect the handover records for the earlier
tablet pass, still present after `assert_fullscreen` was added.

Why the gate passed: `assert_fullscreen` compared the **display root node's**
bounds with the display size. The display root always matches the display, so
the check could not fail. It now checks the app's own node for `package="$PKG"`
and fails outright if `com.google.android.apps.nexuslauncher` appears anywhere
in the tree.

So the next tablet pass is the thing to run, and it must be read for
`fullscreen ok` in the log *and* have one frame opened at full size before
anything is composed. A frame from that pass is the only acceptable source for
the iPad set.

## What the next pass needs, in order

1. Dispatch `store_shots.yml` with `surface=tablet`, `langs=en,ar`, `only=all`.
   A next-gen-only run (`only=nextgen`) is already in flight from this pass:
   run `51056650591`, English only, to fill the one frame the last run missed.
2. Read the log for `fullscreen ok 2048x2732` and for zero `LAUNCHER_fullscreen`
   rejections. If the app is still windowed, the fix belongs in the emulator
   config (`-no-window` plus a device profile that does not put the activity in
   freeform), not in the walk.
3. Compose with `tool/compose_store_frames.py sheet en <capture dir> <out> ipad`
   (and `ar`). It writes `01_01_02_quiz.png` … `10_10_06_room_answer.png` at
   2048x2732.
4. Open all 20 at full size before committing them.

## The compositor, and why it exists

The script that composed the phone set was never committed. This one was
measured back out of the delivered art, and it reproduces it: composed from
`en_1290x2796_20_quiz.png` at phone size it differs from the delivered
`en_01_02_quiz.png` by 7.3/255 mean absolute difference, which is the
background reconstruction and sub-pixel type placement, not layout.

Measured geometry (1290x2796): eyebrow ink y 143..219, headline line 1 ink top
265 with a 136px step, device outer rect (188,708)-(1101,2610) with a 34px
bezel, caption ink top 2618. Type is Almarai; the headline is Almarai ExtraBold,
the caption Almarai Regular.

The background is taken from a delivered frame: the device and the text are
masked, the hole is filled by diffusion so the arcs continue across it, and the
result is cached per canvas size in `/tmp/bgcache`. Nothing is invented.

For 2048x2732 the layout cannot keep the phone's proportions, because the
capture is 0.75 as wide as it is tall and the phone's is 0.46: the device is
much taller for the same width. The iPad geometry in the script gives the copy
70..690, the device 700..2600 and the caption 2612..2700, and the type size is
the smaller of the width fit and the room the block has. The iPad layout has
been rendered and looked at, but only against a bad capture, so it still needs
one pass against a real fullscreen capture before it is trusted.

## The copy, transcribed from the delivered phone art

`tool/creative-nclexrn.json` holds the ten frames per language: eyebrow,
headline lines and caption, exactly as they read in the delivered set, plus the
capture each frame was composed from. Nothing here is new copy; it is the
approved set, so the iPad set says the same thing.

Frame order and the capture behind each one (confident matches, by comparing
the screen area of each delivered frame against every capture):

| # | file | capture |
|---|---|---|
| 01 | 01_02_quiz | 20_quiz |
| 02 | 02_04_rationale | 22_rationale |
| 03 | 03_05_nextgen | 13_nextgen |
| 04 | 04_07_exam | 30_exam |
| 05 | 05_08_exam_running | 31_exam_running |
| 06 | 06_09_exam_answer | 32_exam_result — **unconfirmed** |
| 07 | 07_03_answer | 21_quiz_selected — **unconfirmed** |
| 08 | 08_10_review | 40_review |
| 09 | 09_12_progress | 50_progress |
| 10 | 10_06_room_answer | 13n_3 — **unconfirmed** |

The three unconfirmed rows matched three or four candidates within 0.1 mean
absolute difference, so the screen in the delivered frame cannot be told apart
from them at thumbnail resolution. Confirm each by opening the delivered frame
and the candidate capture side by side before composing, or the frame will show
a screen that does not match its caption.

## Harness defects fixed on this branch (all from run 50963073024)

1. `transition()` called `need_any()`, which was never defined. Every
   transition "failed", restarted the app and reported a blocking error.
2. `identify` is not installed on the runner, so every frame reported `sd=n/a`
   and the flat-frame gate passed everything without measuring. The workflow
   installs ImageMagick, and an unmeasurable frame is now a blocking error.
3. The Arabic pass checked the Arabic home waypoint before switching language,
   and `pm clear` had reset the app to English.
4. A fixed pixel swipe never reached the case-study chip, so the English
   next-gen frame was never captured. `scroll_to()` swipes a fraction of the
   display and checks the tree after every swipe.
5. The next-gen and weak walks asserted `Question 1 of`, which is on the quiz
   screen too. The chip is now found and tapped by its own label.
6. When the app died on the phone pass, `ensure_app` kept returning and 98 shots
   of the launcher were taken and named. It now force-stops, retries once, and
   stops the walk after three failures.
7. `assert_fullscreen` could not fail (see above).

## The assertion rule (three instances today, so it is a rule)

An assertion must name a string **only the destination screen carries**, and it
must be made **after leaving the screen it started from**. Both halves have now
failed separately, in three places, and each time the frames looked plausible:

1. nclexrn rationale: the step had no assertion, and the home screen was
   captured under a rationale filename.
2. nclexrn next-gen: the assertion was `Question 1 of`, which the quiz screen
   carries as well, so it could pass on the wrong screen.
3. asvabprep Arabic: the walk tapped العربية on settings and then asserted the
   home card's text while the settings tree was still on screen, which reported
   a missed waypoint and "language ar did not switch" on a switch that had
   worked. Every ar frame after it was English labelled Arabic.

A string present on two screens proves nothing, and a string asserted before
the transition completes proves nothing either.
