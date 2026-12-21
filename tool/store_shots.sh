#!/usr/bin/env bash
# Store screenshot capture from the real release APK on a real emulator.
# Drives the running app with adb and captures native PNGs at the store's
# own pixel sizes. Before every capture it asserts the app is the focused
# window, because a BACK that exits the app otherwise records the launcher.
# Saves the uiautomator tree beside every frame. No app code, no upload.
set -uo pipefail
PKG="${PKG:-com.roidnet.nclexrn}"
OUT=store-shots
mkdir -p "$OUT"
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"
LANGS="${1:-en,ar}"
SIZES="${SIZES:-1290x2796:480 2048x2732:320}"

dump_ui() {
  adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1
}
ensure_app() {
  local tries=0 focus
  while [ "$tries" -lt 3 ]; do
    focus=$(adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus || true)
    if printf '%s' "$focus" | grep -q "$PKG"; then return 0; fi
    echo "not foreground (${focus:-none}); starting app"
    adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1
    sleep 7
    tries=$((tries + 1))
  done
  echo "WARN: app not confirmed foreground"
  return 1
}
FLAT=0
shot() {
  ensure_app
  adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null
  dump_ui
  cp "$OUT/ui.xml" "$OUT/$1.xml" 2>/dev/null
  # A flat frame is a launcher, a blank screen or a frozen app: fail loudly
  # rather than ship it. standard deviation over the whole image.
  local sd
  sd=$(identify -format '%[fx:standard_deviation]' "$OUT/$1.png" 2>/dev/null || true)
  if [ -n "$sd" ] && awk -v v="$sd" 'BEGIN{exit !(v < 0.03)}'; then
    echo "::error::flat frame $1 (standard deviation $sd)"
    FLAT=$((FLAT + 1))
  fi
  echo "shot $1 (sd=${sd:-n/a})"
}
tap_any() {
  local cands="$1" needle xy
  dump_ui
  while IFS= read -r needle; do
    [ -z "$needle" ] && continue
    xy=$(tr '>' '>\n' < "$OUT/ui.xml" | grep -i -F -- "$needle" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' | awk '{printf "%d %d", int(($1+$3)/2), int(($2+$4)/2)}')
    if [ -n "$xy" ]; then echo "tap '$needle' -> $xy"; adb shell input tap $xy; sleep 2; return 0; fi
  done < <(printf '%s' "$cands" | tr '|' '\n')
  echo "MISS: $cands"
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
  ensure_app
}

adb shell settings put global hide_error_dialogs 1 >/dev/null 2>&1
adb shell settings put secure accessibility_enabled 1 >/dev/null 2>&1
adb uninstall "$PKG" >/dev/null 2>&1
adb install "$APK" || { echo "::error::install failed"; exit 1; }
adb logcat -c >/dev/null 2>&1

for LANG in $(printf '%s' "$LANGS" | tr ',' ' '); do
  echo "===== language $LANG ====="
  adb shell pm clear "$PKG" >/dev/null 2>&1
  set_size 1290x2796 480
  restart_app
  shot "${LANG}_onboarding"
  tap_any "Skip|تخطي|Next|التالي"
  sleep 2
  shot "${LANG}_after_onboarding"
  tap_any "Not now|ليس الآن|Close|إغلاق"
  sleep 2
  shot "${LANG}_home_first"
  tap_frac 0.93 0.045
  sleep 2
  shot "${LANG}_settings_first"
  if [ "$LANG" = "ar" ]; then tap_any "العربية"; else tap_any "English"; fi
  sleep 2
  shot "${LANG}_lang_set"
  adb shell input keyevent KEYCODE_BACK; sleep 2
  ensure_app

  for S in $SIZES; do
    PX="${S%%:*}"; DPI="${S##*:}"
    TAG="${LANG}_${PX}"
    echo "----- $TAG -----"
    set_size "$PX" "$DPI"
    restart_app
    shot "${TAG}_10_home"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_11_home_scrolled"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_12_home_scrolled2"
    adb shell input swipe 500 900 500 1700 400; sleep 2
    ensure_app
    tap_any "Start practice|ابدأ التدريب"
    sleep 2
    shot "${TAG}_20_quiz_question"
    adb shell input swipe 500 1500 500 1100 300; sleep 1
    shot "${TAG}_20b_quiz_question_full"
    tap_frac 0.5 0.42
    shot "${TAG}_21_quiz_selected"
    tap_any "Check|Submit|Show answer|إظهار الإجابة|تحقق|أرسل"
    sleep 2
    shot "${TAG}_22_rationale"
    adb shell input swipe 500 1600 500 700 400; sleep 2
    shot "${TAG}_23_rationale_scrolled"
    # one BACK only: the quiz is a pushed route, a second one exits the app
    adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app
    shot "${TAG}_24_after_quiz"
    tap_any "Mock exam|اختبار تجريبي"
    sleep 2
    shot "${TAG}_30_exam"
    tap_any "Start mock exam|ابدأ الاختبار التجريبي"
    sleep 2
    tap_any "Start|ابدأ"
    sleep 4
    shot "${TAG}_31_exam_running"
    adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app
    tap_any "Mistakes|الأخطاء"
    sleep 2
    shot "${TAG}_40_review"
    tap_any "Progress|التقدم"
    sleep 2
    shot "${TAG}_50_progress"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_51_progress_scrolled"
    tap_any "Rounds|الجولات"
    sleep 2
    shot "${TAG}_60_back_home"
  done
done

adb shell wm size reset >/dev/null 2>&1
adb shell wm density reset >/dev/null 2>&1
echo "--- crash check ---"
if adb logcat -d 2>/dev/null | grep -E 'FATAL EXCEPTION|ANR in '"$PKG" >/dev/null; then
  echo "::error::FATAL or ANR in logcat"
else
  echo "OK: no FATAL/ANR"
fi
ls "$OUT" | wc -l
if [ "$FLAT" -gt 0 ]; then
  echo "::error::$FLAT flat frame(s) captured; the set is not usable"
  exit 1
fi
exit 0
