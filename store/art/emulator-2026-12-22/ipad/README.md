# iPad (2048x2732) store frames — nclexrn

Composed from real emulator captures of the release build (no mocks, no widget
tests, no hand-built screens). Phone set lives next to this in
`../apple/<lang>/`; this directory is the tablet layout.

## Sources
- Captures: Actions run 50963073024, job "tablet" (en + ar), artifact 17510513003,
  plus run 51056650591 (en, `only=nextgen`, tablet) and run 51085014912 (ar,
  `only=nextgen`, tablet) for `13_nextgen`, which the first tablet pass did not
  reach in either language.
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

## The Arabic Next-Gen frame
The Arabic walk now reaches the Next-Gen screen. The wait used to look for the
round counter, which the plain quiz screen also carries, so the pass stopped on
an ordinary question card; it now waits for the `nextGen` chip, which only that
screen has. Run 51085014912 (ar, only=nextgen, tablet) captured it: chip
"تدريب الجيل الجديد", "اختر كل ما ينطبق", the partial-credit line and "إرسال".
The Arabic Next-Gen round carries 10 questions where the English one carries 22,
so the counter reads "السؤال 1 من 10"; the chip and the select-all controls are
what identify the screen.

## Frame 06 copy
The tablet capture of the exam is a question in progress (Question 1 of 25, clock
running, no feedback row), so its copy now describes that: "Exam conditions, no
hints" / "Timed, 25 questions, one sitting", Arabic "ظروف الاختبار بلا تلميحات" /
"بوقت محدد، 25 سؤالًا، جلسة واحدة". The feedback claim lives on 02 and 07, whose
screens show the marked answer with the rationale for every option.

The phone set's en 06 does show feedback (answered exam question, "Why each
answer?" visible), so its original caption stays. The phone set's ar 06 is an
unanswered Next-Gen select-all question, so its caption was changed to the same
accurate wording as the tablet frame. No other phone frame was touched.

## Files
`<NN>_<walk step>.png`, same order as the phone set: quiz, rationale, next-gen
(en only), exam intro, exam running, exam answered, answer marked, mistakes
review, progress, room/case answer.
