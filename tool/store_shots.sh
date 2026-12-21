#!/usr/bin/env bash
# Store screenshot capture from the real release APK on a real emulator.
# Drives the running app with adb (uiautomator label taps), captures native
# PNGs at each store pixel size, and saves the UI tree beside every frame so
# a failed tap is diagnosable from the artifacts.
# No app code, no store upload. Output: store-shots/<lang>_<size>_<step>.png
set -uo pipefail
PKG=com.roidnet.nclexrn
OUT=store-shots
mkdir -p "$OUT"
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"
LANGS="${1:-en,ar}"

shot() { adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null; echo "shot $1"; }
dump_ui() {
  adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1
}
# tap_any "Label A|Label B" -> taps the first node whose text/content-desc
# contains one of the candidates (case-insensitive), else prints MISS.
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
# tap_frac x y : tap at a fraction of the current screen
tap_frac() {
  local w h
  w=$(adb shell wm size | sed -E 's/.*: ([0-9]+)x([0-9]+).*/\1/')
  h=$(adb shell wm size | sed -E 's/.*: ([0-9]+)x([0-9]+).*/\2/')
  local x y
  x=$(awk -v w="$w" -v f="$1" 'BEGIN{printf "%d", w*f}')
  y=$(awk -v h="$h" -v f="$2" 'BEGIN{printf "%d", h*f}')
  echo "tap frac $1,$2 -> $x $y"
  adb shell input tap "$x" "$y"; sleep 2
}
set_size() { # $1 = WxH, $2 = dpi
  adb shell wm size "$1" >/dev/null 2>&1
  adb shell wm density "$2" >/dev/null 2>&1
  sleep 2
}
restart_app() {
  adb shell am force-stop "$PKG" >/dev/null 2>&1
  sleep 1
  adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1
  sleep 9
}

adb shell settings put global hide_error_dialogs 1 >/dev/null 2>&1
adb shell settings put secure accessibility_enabled 1 >/dev/null 2>&1
adb uninstall "$PKG" >/dev/null 2>&1
adb install "$APK" || { echo "::error::install failed"; exit 1; }
adb logcat -c >/dev/null 2>&1

for LANG in $(printf '%s' "$LANGS" | tr ',' ' '); do
  echo "===== language $LANG ====="
  # Fresh state so onboarding and the first-run paywall are captured once,
  # then set the app language from its own settings segment.
  adb shell pm clear "$PKG" >/dev/null 2>&1
  set_size 1290x2796 480
  restart_app
  shot "${LANG}_fresh_00_launch"
  tap_any "Skip|تخطي|Next|التالي"
  sleep 2
  shot "${LANG}_fresh_01_after_onboarding"
  tap_any "Not now|ليس الآن|Close|إغلاق"
  sleep 2
  shot "${LANG}_fresh_02_home"
  # settings -> language segment (labels are literal English/العربية)
  tap_frac 0.93 0.045
  sleep 2
  shot "${LANG}_fresh_03_settings"
  if [ "$LANG" = "ar" ]; then tap_any "العربية"; else tap_any "English"; fi
  sleep 2
  shot "${LANG}_fresh_04_lang_set"
  adb shell input keyevent KEYCODE_BACK; sleep 2

  for SIZE in 1290x2796:480 1179x2556:480 2048x2732:320 1080x1920:480; do
    PX="${SIZE%%:*}"; DPI="${SIZE##*:}"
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
    # practice -> a real question, answer it, read the rationale
    tap_any "Start practice|ابدأ التدريب"
    sleep 2
    shot "${TAG}_20_quiz_question"
    tap_frac 0.5 0.42
    shot "${TAG}_21_quiz_selected"
    tap_any "Check|Submit|Show answer|إظهار الإجابة|تحقق|أرسل"
    sleep 2
    shot "${TAG}_22_rationale"
    adb shell input swipe 500 1600 500 700 400; sleep 2
    shot "${TAG}_23_rationale_scrolled"
    adb shell input keyevent KEYCODE_BACK; sleep 2
    adb shell input keyevent KEYCODE_BACK; sleep 2
    # mock exam tab
    tap_any "Mock exam|اختبار تجريبي"
    sleep 2
    shot "${TAG}_30_exam"
    tap_any "Start mock exam|ابدأ الاختبار التجريبي"
    sleep 2
    tap_any "Start|ابدأ"
    sleep 4
    shot "${TAG}_31_exam_running"
    adb shell input keyevent KEYCODE_BACK; sleep 2
    adb shell input keyevent KEYCODE_BACK; sleep 2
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
if adb logcat -d 2>/dev/null | grep -E 'FATAL EXCEPTION|ANR in com.roidnet.nclexrn' >/dev/null; then
  echo "::error::FATAL or ANR in logcat"
else
  echo "OK: no FATAL/ANR"
fi
ls -la "$OUT" | tail -20
exit 0
