# iPad (2048x2732) store frames — nclexrn

Composed from real emulator captures of the release build (no mocks, no widget
tests, no hand-built screens). Phone set lives next to this in
`../apple/<lang>/`; this directory is the tablet layout.

## Sources
- Captures: Actions run 50963073024, job "tablet" (en + ar), artifact 17510513003,
  plus run 51056650591 (en, `only=nextgen`, tablet), artifact 17548860167 for
  `13_nextgen`, which the first tablet pass did not reach.
- Compositor: `tool/compose_store_frames.py` with `tool/creative-nclexrn.json`.
- Command per language:
  `BG_SRC=store/art/emulator-2026-12-22/apple/<lang>_01_02_quiz.png \
   FONT_REG=assets/fonts/Almarai-Regular.ttf TRIM_BOTTOM=120 \
   python3 tool/compose_store_frames.py sheet <lang> <capture-dir> <out-dir> ipad`

## The 120px bottom trim
On this emulator the app window ends 120px above the display bottom and the
Android 13 taskbar (launcher icons, other apps) occupies that strip. The app's
own node reports `[0,0][2048,2612]`, so the capture includes the taskbar. Every
frame here is composed with `TRIM_BOTTOM=120`, which cuts the strip and keeps the
app's own bottom navigation bar and its labels intact. No frame is cropped
anywhere else, and no frame covers a name or a label.

## Dropped screen
- **ar / 03_05_nextgen is not in this set.** The Arabic walk never reached the
  Next-Gen practice screen: `tool/store_shots.sh` locates the entry by the
  English label `Next-Gen case studies` (line ~290), so in the Arabic UI the tap
  landed on a plain question card and the shot is a normal single-answer
  question. Publishing it under the "new question style" caption would be a
  caption that the screen does not support. The Arabic set therefore ships 9
  frames until the walk is given the Arabic label and the pass is re-shot.
  English 03 is correct (Question 1 of 22, "Next-Gen practice", select-all with
  partial credit, Submit).

## Known copy/screen mismatch, inherited from the approved phone set
- **06_09_exam_answer**: the caption reads "Feedback inside the mock too / Every
  answer explained as you go", but the captured exam screen shows the question
  unanswered (timer running, no feedback row). The exam shows feedback on
  submission, and the walk's `32_exam_result` shot was taken before that. The
  phone set pairs the same caption with the same screen, so this is a set-wide
  copy question, not a tablet regression: either the caption changes to describe
  the timed exam, or the pass needs a shot of the submitted-exam feedback.

## Files
`<NN>_<walk step>.png`, same order as the phone set: quiz, rationale, next-gen
(en only), exam intro, exam running, exam answered, answer marked, mistakes
review, progress, room/case answer.
