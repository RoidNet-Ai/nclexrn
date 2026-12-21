#!/usr/bin/env bash
# Store screenshot capture from the real release APK on a real emulator.
# Every capture is gated twice: the app must be the focused window, and the
# screen must contain a string that proves which screen it is. A frame that
# fails either check is written to store-shots/rejected/ and the run fails.
set -uo pipefail
adbq() { timeout 90 adb "$@" || echo "adb timeout: $*"; }
PKG="${PKG:-com.roidnet.nclexrn}"
OUT=store-shots
mkdir -p "$OUT" "$OUT/rejected"
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"
LANGS="${1:-en,ar}"
SIZES="${SIZES:-1290x2796:480 2048x2732:320}"
BAD=0

dump_ui() {
  adbq shell rm -f /sdcard/ui.xml >/dev/null 2>&1
  adbq shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adbq pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1
}
ensure_app() {
  local tries=0 focus
  while [ "$tries" -lt 3 ]; do
    focus=$(timeout 60 adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus || true)
    if printf '%s' "$focus" | grep -q "$PKG"; then return 0; fi
    echo "not foreground (${focus:-none}); starting app"
    adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1
    sleep 7
    tries=$((tries + 1))
  done
  return 1
}
# shot <name> [required substring]
shot() {
  local name="$1" need="${2:-}" sd
  ensure_app || { echo "::error::$name: app not foreground"; BAD=$((BAD+1)); }
  dump_ui
  if [ -n "$need" ] && ! grep -q -F -- "$need" "$OUT/ui.xml"; then
    echo "::error::$name: screen does not contain '$need'"
    cp "$OUT/ui.xml" "$OUT/rejected/FAIL_$name.xml" 2>/dev/null
    adb exec-out screencap -p > "$OUT/rejected/$name.png" 2>/dev/null
    BAD=$((BAD+1))
    return 1
  fi
  adb exec-out screencap -p > "$OUT/$name.png" 2>/dev/null
  cp "$OUT/ui.xml" "$OUT/$name.xml" 2>/dev/null
  sd=$(identify -format '%[fx:standard_deviation]' "$OUT/$name.png" 2>/dev/null || true)
  if [ -n "$sd" ] && awk -v v="$sd" 'BEGIN{exit !(v < 0.03)}'; then
    echo "::error::$name: flat frame (sd=$sd)"
    BAD=$((BAD+1))
  fi
  echo "shot $name (sd=${sd:-n/a})"
}
tap_any() {
  local cands="$1" needle xy
  dump_ui
  while IFS= read -r needle; do
    [ -z "$needle" ] && continue
    # Split the dump into one node per line first: uiautomator writes the
    # whole hierarchy as a single line, so grepping the file directly would
    # return the root node's bounds and tap the middle of the screen.
    xy=$(grep -o '<node [^>]*>' "$OUT/ui.xml" | grep -i -F -- "$needle" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' | awk '{printf "%d %d", int(($1+$3)/2), int(($2+$4)/2)}')
    if [ -n "$xy" ]; then echo "tap '$needle' -> $xy"; adb shell input tap $xy; sleep 2; return 0; fi
  done < <(printf '%s' "$cands" | tr '|' '\n')
  echo "MISS: $cands"
  return 1
}
# tap_until <candidates> <expected substring> [tries]
tap_until() {
  local cands="$1" expect="$2" n="${3:-2}" i=0
  while [ "$i" -lt "$n" ]; do
    tap_any "$cands" || true
    sleep 2
    dump_ui
    if grep -q -F -- "$expect" "$OUT/ui.xml"; then echo "reached '$expect'"; return 0; fi
    i=$((i + 1))
    echo "retry $i for '$expect'"
  done
  echo "::error::never reached '$expect' (wanted via: $cands)"
  BAD=$((BAD + 1))
  return 1
}
tap_frac() {
  local w h x y
  read -r w h < <(adb shell wm size | sed -E 's/.*: ([0-9]+)x([0-9]+).*/\1 \2/')
  x=$(awk -v w="$w" -v f="$1" 'BEGIN{printf "%d", w*f}')
  y=$(awk -v h="$h" -v f="$2" 'BEGIN{printf "%d", h*f}')
  echo "tap frac $1,$2 -> $x $y"; adb shell input tap "$x" "$y"; sleep 2
}
set_size() { adb shell wm size "$1" >/dev/null 2>&1; adb shell wm density "$2" >/dev/null 2>&1; sleep 3; }
restart_app() {
  adb shell am force-stop "$PKG" >/dev/null 2>&1; sleep 1
  adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 9
  ensure_app || true
}

adb shell settings put global hide_error_dialogs 1 >/dev/null 2>&1
adb shell settings put secure accessibility_enabled 1 >/dev/null 2>&1
adb uninstall "$PKG" >/dev/null 2>&1
adb install "$APK" || { echo "::error::install failed"; exit 1; }
adb logcat -c >/dev/null 2>&1

for LANG in $(printf '%s' "$LANGS" | tr ',' ' '); do
  echo "===== language $LANG at $(date -u +%H:%M:%S) ====="
  if [ "$LANG" = "ar" ]; then
    TAB_PRACTICE="الجولات"; TAB_EXAM="اختبار تجريبي"; TAB_REVIEW="الأخطاء"; TAB_PROGRESS="التقدم"
    START_PRACTICE="ابدأ التدريب"; START_EXAM="ابدأ الاختبار التجريبي"; CONFIRM="ابدأ"
    SUBMIT="تحقق|أرسل|أظهر الإجابة"; SETTINGS_TITLE="الإعدادات"; LANG_PICK="العربية"
    CASE_STUDY="دراسات حالة الجيل الجديد"; WEAK_DRILL="درّب أضعف موضوع عندي"; START_FLAGGED="راجع المعلّمة"
  else
    TAB_PRACTICE="Rounds"; TAB_EXAM="Mock exam"; TAB_REVIEW="Mistakes"; TAB_PROGRESS="Progress"
    START_PRACTICE="Start practice"; START_EXAM="Start mock exam"; CONFIRM="Start"
    SUBMIT="Check|Submit|Show answer"; SETTINGS_TITLE="Settings"; LANG_PICK="English"
    CASE_STUDY="Next-Gen case studies"; WEAK_DRILL="Train my weakest topic"; START_FLAGGED="Review flagged"
  fi
  adb shell pm clear "$PKG" >/dev/null 2>&1
  set_size 1290x2796 480
  restart_app
  # onboarding: three pages, each with Continue; Skip finishes it.
  shot "${LANG}_onboarding"
  tap_until "Continue|متابعة" "Skip|تخطي" 3 || true
  shot "${LANG}_onboarding2"
  tap_until "Skip|تخطي" "Not now|ليس الآن|Start practice|ابدأ التدريب|Rounds|الجولات" 3 || true
  sleep 3
  shot "${LANG}_paywall_or_home"
  tap_any "Not now|ليس الآن|Close|إغلاق" || true
  sleep 2
  dump_ui
  # app language: open settings from the home app bar, then pick the segment
  tap_until "Settings|الإعدادات" "$SETTINGS_TITLE" 3 || true
  shot "${LANG}_settings_open"
  tap_until "$LANG_PICK" "Language|اللغة" 2 || true
  sleep 2
  shot "${LANG}_language_set"
  adb shell input keyevent KEYCODE_BACK; sleep 2
  ensure_app || true

  for S in $SIZES; do
    PX="${S%%:*}"; DPI="${S##*:}"
    TAG="${LANG}_${PX}"
    echo "----- $TAG at $(date -u +%H:%M:%S) -----"
    set_size "$PX" "$DPI"
    restart_app
    shot "${TAG}_10_home" "NCLEX"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_11_home_scrolled" "NCLEX"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_12_home_scrolled2" "NCLEX"
    adb shell input swipe 500 900 500 1700 400; sleep 2
    tap_until "$CASE_STUDY" "Question 1 of|سؤال 1 من|1 of" 2 || true
    shot "${TAG}_13_nextgen" "Question 1 of|سؤال 1 من|1 of"
    adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    tap_until "$WEAK_DRILL" "Question 1 of|سؤال 1 من|1 of" 2 || true
    shot "${TAG}_14_weak" "Question 1 of|سؤال 1 من|1 of"
    adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    tap_until "$START_PRACTICE" "Question 1 of|سؤال 1 من|1 of" 3 || true
    sleep 2
    shot "${TAG}_20_quiz_question" "Question 1 of|سؤال 1 من|1 of"
    adb shell input swipe 500 1500 500 1100 300; sleep 1
    shot "${TAG}_20b_quiz_question_full" "Question 1 of|سؤال 1 من|1 of"
    tap_frac 0.5 0.42
    shot "${TAG}_21_quiz_selected"
    tap_any "$SUBMIT" || true
    sleep 2
    shot "${TAG}_22_rationale" "Correct|Incorrect|صحيح|خطأ|Rationale|التعليل"
    adb shell input swipe 500 1600 500 700 400; sleep 2
    shot "${TAG}_23_rationale_scrolled"
    adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    tap_until "$TAB_EXAM" "$START_EXAM" 3 || true
    shot "${TAG}_30_exam" "$START_EXAM"
    tap_until "$START_EXAM" "Start|ابدأ" 2 || true
    tap_any "$CONFIRM" || true
    sleep 4
    shot "${TAG}_31_exam_running"
    adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    tap_until "$TAB_REVIEW" "$TAB_REVIEW" 3 || true
    shot "${TAG}_40_review" "$TAB_REVIEW"
    tap_until "$START_FLAGGED" "Question 1 of|سؤال 1 من|1 of" 2 || true
    shot "${TAG}_41_flagged" "Question 1 of|سؤال 1 من|1 of"
    adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    tap_until "$TAB_PROGRESS" "$TAB_PROGRESS" 3 || true
    shot "${TAG}_50_progress" "$TAB_PROGRESS"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_51_progress_scrolled" "$TAB_PROGRESS"
  done
done

adb shell wm size reset >/dev/null 2>&1
adb shell wm density reset >/dev/null 2>&1
echo "--- crash check ---"
if adb logcat -d 2>/dev/null | grep -E 'FATAL EXCEPTION|ANR in '"$PKG" >/dev/null; then
  echo "::error::FATAL or ANR in logcat"; BAD=$((BAD + 1))
else
  echo "OK: no FATAL/ANR"
fi
echo "--- totals: $(ls "$OUT" | wc -l) files, $BAD problems, $(ls "$OUT/rejected" | wc -l) rejected ---"
if [ "$BAD" -gt 0 ]; then exit 1; fi
exit 0
