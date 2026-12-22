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

## The bottom edge, checked at 1:1

The compositor does not crop the capture at all: the whole capture is scaled
into the screen area, so the system gesture bar stays inside the frame and the
app's own bottom navigation bar keeps its labels. Verified at full resolution on
a 990x300 crop of the device's bottom edge, on two phone frames whose screens
carry a bottom nav bar (30_exam, 50_progress): "Rounds / Mock exam / Mistakes /
Progress" complete, the gesture pill below them inside the bezel, then the
caption. Same on the iPad geometry with the Arabic nav labels, complete at 1:1.

What the check did turn up is an aspect defect, now fixed. The screen area was
taken from the frame box, and the box aspect did not match the capture's: the
phone box was 0.4607 against the capture's 0.4613, the iPad box 0.740 against
0.7496. Resizing into it squeezed every frame by up to 1.3% horizontally, which
no one would see by eye but which moves type. The screen rect is now computed
from the capture's own aspect and centred in the bezel; the phone frame's
difference from the delivered art went from 4.80 to 4.45 mean absolute
difference on the screen area, which is the fix confirming itself.

One thing this check cannot clear: on the tablet captures the app's nav bar is
followed by the launcher's app row, because the app is windowed over the
launcher. That is the capture defect above, not a crop.

## A wait condition the destination shares with the place you leave is not a wait condition
`tap_until` waited for the round counter ("السؤال 1 من" / "Question 1 of") before
shooting the Next-Gen frame. The plain quiz screen carries that same counter, so
the loop exited on the first question card it landed on and the Arabic pass
photographed an ordinary question as the Next-Gen screen. The label was never
wrong: `CASE_STUDY` already held the Arabic card title from `app_ar.arb`. The
wait now uses the Next-Gen chip (`nextGen` in `lib/l10n/app_*.arb`: "Next-Gen
practice" / "تدريب الجيل الجديد"), which exists only on the destination, and the
frame shot asserts the same string.

Generalise it: before any wait or assertion, name the string that only the
destination carries. If the origin screen also carries it, the check passes on
the origin and proves nothing. This is the third instance of the class in one
day (rationale screen, "Question 1 of" on the next-gen entry, and this one).

## The tablet bottom strip is the Android taskbar, not a window
The app's own node reports `[0,0][2048,2612]` on a 2048x2732 display. The missing
120px is `config_taskbarHeight`, the launcher's taskbar, which sits outside the
app window and cannot be removed by a launch mode or an immersive flag. The
compositor trims exactly those 120px (`TRIM_BOTTOM=120`) and keeps the app's own
navigation bar and its labels.

## checks/card_fill.py does not apply to these frames
roidnet-workflows `checks/card_fill.py` (569c925) measures paper-only columns at a
card's inner edge and the card width against `screen_w * phone_scale`. It reads
`<repo>/store/screenshots/tools` and imports `canvas2` and `set_config` for the
card palette, so on nclexrn it exits with "no store/screenshots/tools" before it
looks at a frame: this repo composes with `tool/compose_store_frames.py`, which
draws a bezel and resizes the capture into the screen rect. Neither failure mode
exists in a bezel set. Its refusal is not a frame failure.

The equivalent guard for a bezel set is the aspect check: the capture is resized
to the screen rect, so a wrong aspect shows up as a squeezed image, which is how
the earlier 0.4607 vs 0.4613 squeeze was found (mean absolute difference against
the approved art 4.80 to 4.45 after the fix). The edge test has an analogue too
and it was measured on all 19 frames: inside the screen rect, the 40 columns at
each inner edge are 0.7% bezel colour (the rounded corner arc) and 99.3% capture
content.
