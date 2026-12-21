#!/usr/bin/env bash
# Store screenshot capture from the real release APK on a real emulator.
# Gates: the app must be the focused window, the screen must contain a string
# unique to that screen, and no capture may be flat. Ads are blocked by
# cutting the network, so no test-ad banner can land in a frame.
set -uo pipefail
adbq() { timeout 90 adb "$@" || echo "adb timeout: $*"; }
# With a wm size override, uiautomator reports bounds in the override space
# while `input tap` injects in the physical space. Taps must be converted, or
# every tap lands somewhere else on the screen.
phys_scale() {
  timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    END { if (ow == "") { ow=pw; oh=ph } print (pw/ow), (ph/oh) }
  '
}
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
    timeout 90 adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1
    sleep 6
    tries=$((tries + 1))
  done
  return 1
}
shot() {
  local name="$1" need="${2:-}" sd
  ensure_app || { echo "::error::$name: app not foreground"; BAD=$((BAD+1)); }
  dump_ui
  if [ -n "$need" ] && ! grep -q -F -- "$need" "$OUT/ui.xml"; then
    echo "::error::$name: screen does not contain '$need'"
    cp "$OUT/ui.xml" "$OUT/rejected/FAIL_$name.xml" 2>/dev/null
    timeout 90 adb exec-out screencap -p > "$OUT/rejected/$name.png" 2>/dev/null
    BAD=$((BAD+1)); return 1
  fi
  timeout 90 adb exec-out screencap -p > "$OUT/$name.png" 2>/dev/null
  cp "$OUT/ui.xml" "$OUT/$name.xml" 2>/dev/null
  sd=$(identify -format '%[fx:standard_deviation]' "$OUT/$name.png" 2>/dev/null || true)
  if [ -n "$sd" ] && awk -v v="$sd" 'BEGIN{exit !(v < 0.03)}'; then
    echo "::error::$name: flat frame (sd=$sd)"; BAD=$((BAD+1))
  fi
  echo "shot $name (sd=${sd:-n/a})"
}
tap_any() {
  local cands="$1" needle xy
  dump_ui
  while IFS= read -r needle; do
    [ -z "$needle" ] && continue
    # uiautomator writes the hierarchy as one line: split nodes first, or
    # every match returns the root node's bounds and taps screen centre.
    xy=$(grep -o '<node [^>]*>' "$OUT/ui.xml" | grep -i -F -- "$needle" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' | awk '{printf "%d %d", int(($1+$3)/2), int(($2+$4)/2)}')
    if [ -n "$xy" ]; then
      read -r sx sy < <(phys_scale)
      local tx ty
      tx=$(awk -v x="${xy%% *}" -v s="$sx" 'BEGIN{printf "%d", x*s}')
      ty=$(awk -v y="${xy##* }" -v s="$sy" 'BEGIN{printf "%d", y*s}')
      echo "tap '$needle' -> $xy override, $tx $ty physical"
      timeout 60 adb shell input tap "$tx" "$ty"; sleep 2; return 0
    fi
  done < <(printf '%s' "$cands" | tr '|' '\n')
  echo "MISS: $cands"; return 1
}
# tap_until <candidates> <string unique to the target screen>
tap_until() {
  local cands="$1" expect="$2" i=0
  while [ "$i" -lt 2 ]; do
    tap_any "$cands" || true
    sleep 2
    dump_ui
    if grep -q -F -- "$expect" "$OUT/ui.xml"; then echo "reached '$expect'"; return 0; fi
    i=$((i + 1)); echo "retry $i for '$expect'"
  done
  echo "::error::never reached '$expect' (via: $cands)"; BAD=$((BAD + 1)); return 1
}
tap_frac() {
  local w h x y sx sy
  read -r w h < <(timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    END { if (ow != "") print ow, oh; else print pw, ph }')
  read -r sx sy < <(phys_scale)
  x=$(awk -v w="$w" -v f="$1" -v s="$sx" 'BEGIN{printf "%d", w*f*s}')
  y=$(awk -v h="$h" -v f="$2" -v s="$sy" 'BEGIN{printf "%d", h*f*s}')
  echo "tap frac $1,$2 -> $x $y physical"; timeout 60 adb shell input tap "$x" "$y"; sleep 2
}
set_size() { adbq shell wm size "$1" >/dev/null 2>&1; adbq shell wm density "$2" >/dev/null 2>&1; sleep 3; }
restart_app() {
  adbq shell am force-stop "$PKG" >/dev/null 2>&1; sleep 1
  timeout 90 adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 7
  ensure_app || true
}

adbq shell settings put global hide_error_dialogs 1 >/dev/null 2>&1
adbq shell settings put secure accessibility_enabled 1 >/dev/null 2>&1
adbq uninstall "$PKG" >/dev/null 2>&1
adbq install "$APK" || { echo "::error::install failed"; exit 1; }
# No network: the ad SDK cannot fetch a creative, so no test-ad banner and no
# interstitial can appear inside a store frame.
adbq shell cmd connectivity airplane-mode enable >/dev/null 2>&1 || adbq shell settings put global airplane_mode_on 1 >/dev/null 2>&1
adbq shell svc wifi disable >/dev/null 2>&1
adbq shell svc data disable >/dev/null 2>&1
adbq logcat -c >/dev/null 2>&1

for LANG in $(printf '%s' "$LANGS" | tr ',' ' '); do
  echo "===== language $LANG at $(date -u +%H:%M:%S) ====="
  if [ "$LANG" = "ar" ]; then
    START_PRACTICE="ابدأ التدريب"; Q1="السؤال 1 من"; EXAM="اختبار تجريبي"; EXAM_FACT="اختبار تكيفي"
    REVIEW="الأخطاء"; REVIEW_T="مراجعة الأخطاء"; PROGRESS="التقدم"; READY="جاهزيتك"; LANG_PICK="العربية"
  else
    START_PRACTICE="Start practice"; Q1="Question 1 of"; EXAM="Mock exam"; EXAM_FACT="computer adaptive"
    REVIEW="Mistakes"; REVIEW_T="Mistakes review"; PROGRESS="Progress"; READY="Your readiness"; LANG_PICK="English"
  fi
  adbq shell pm clear "$PKG" >/dev/null 2>&1
  set_size 1290x2796 480
  restart_app
  shot "${LANG}_onboarding"
  tap_any "Skip|تخطي" || true
  sleep 2
  restart_app                      # the post-onboarding paywall shows once only
  shot "${LANG}_home_first" "$START_PRACTICE"
  # settings gear sits at the top-right of the home app bar
  tap_frac 0.94 0.084
  sleep 2
  shot "${LANG}_settings_open"
  tap_any "$LANG_PICK" || true
  sleep 3
  shot "${LANG}_language_set" "$START_PRACTICE"
  adbq shell input keyevent KEYCODE_BACK; sleep 2
  ensure_app || true

  for S in $SIZES; do
    PX="${S%%:*}"; DPI="${S##*:}"
    TAG="${LANG}_${PX}"
    echo "----- $TAG at $(date -u +%H:%M:%S) -----"
    set_size "$PX" "$DPI"
    restart_app
    shot "${TAG}_10_home" "$START_PRACTICE"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_11_home_scrolled" "$START_PRACTICE"
    adb shell input swipe 500 900 500 1700 400; sleep 2
    tap_until "$START_PRACTICE" "$Q1" || true
    sleep 2
    shot "${TAG}_20_quiz" "$Q1"
    tap_frac 0.5 0.55
    shot "${TAG}_21_quiz_selected" "$Q1"
    tap_any "Check|Submit|Show answer|تحقق|أظهر الإجابة" || true
    sleep 2
    shot "${TAG}_22_rationale"
    adb shell input swipe 500 1600 500 700 400; sleep 2
    shot "${TAG}_23_rationale_scrolled"
    adbq shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    tap_until "$EXAM" "$EXAM_FACT" || true
    shot "${TAG}_30_exam" "$EXAM_FACT"
    tap_until "$REVIEW" "$REVIEW_T" || true
    shot "${TAG}_40_review" "$REVIEW_T"
    tap_until "$PROGRESS" "$READY" || true
    shot "${TAG}_50_progress" "$READY"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_51_progress_scrolled" "$READY"
  done
done

adbq shell wm size reset >/dev/null 2>&1
adbq shell wm density reset >/dev/null 2>&1
echo "--- crash check ---"
if adb logcat -d 2>/dev/null | grep -E 'FATAL EXCEPTION|ANR in '"$PKG" >/dev/null; then
  echo "::error::FATAL or ANR in logcat"; BAD=$((BAD + 1))
else
  echo "OK: no FATAL/ANR"
fi
echo "--- totals: $(ls "$OUT" | wc -l) files, $BAD problems, $(ls "$OUT/rejected" | wc -l) rejected ---"
if [ "$BAD" -gt 0 ]; then exit 1; fi
exit 0
