#!/usr/bin/env bash
# Store screenshot capture from the real release APK on a real emulator.
#
# Five defects this harness exists to prevent. Every one produced frames that
# looked plausible, and every one was a belief about the device that had not
# been checked:
#   1. uiautomator writes the hierarchy as ONE line. Splitting with `tr` does
#      nothing, so a label search returns the root node's bounds and every tap
#      lands at screen centre. Split with `grep -o '<node [^>]*>'` instead.
#   2. A BACK that exits the app leaves the launcher on screen. Assert the app
#      is the focused window before every capture.
#   3. A uniform frame is a launcher, a blank screen or a frozen app. Fail on
#      a standard deviation under 0.03 rather than shipping it.
#   4. With a `wm size` override, uiautomator bounds and `input tap` may use
#      different coordinate spaces. Do not assume either: tap, then check that
#      the screen changed, and try the other space if it did not.
#   5. With network and no AdMob ids the SDK serves TEST AD creatives, which
#      render inside the app. Airplane mode before the walk.
# Plus: assert on a string unique to the destination screen, never on the
# label of the thing being tapped, because that label is on screen either way.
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
SIZES="${SIZES:-1290x2796:480}"
BAD=0
MISS=0
DEAD=0
# Which sections of the walk to run: all, quiz or nextgen. A focused run exists
# because a whole pass costs forty minutes and one missing frame should not.
ONLY="${ONLY:-all}"
want() { [ "$ONLY" = "all" ] || [ "$ONLY" = "$1" ]; }


# Signature of what is on screen, ignoring the status-bar clock, so a tap can
# be checked for having changed anything at all.
ui_sig() {
  grep -o '<node [^>]*>' "$OUT/ui.xml" 2>/dev/null \
    | grep -o 'content-desc="[^"]*"' | grep -v 'content-desc=""' | md5sum | cut -d' ' -f1
}
# Confirm a screen is present without capturing it. Used for waypoints whose
# own text is banned in a frame (home shows the free counts, settings shows the
# developer name), so they can be navigated through but never shot.
check_screen() {
  local marker="$1" name="$2" m
  dump_ui
  while IFS= read -r m; do
    [ -z "$m" ] && continue
    if grep -q -F -- "$m" "$OUT/ui.xml"; then echo "ok at $name"; return 0; fi
  done < <(printf '%s\n' "$marker" | tr '|' '\n')
  echo "MISSED waypoint $name (wanted '$marker'); screen says: $(grep -o 'content-desc="[^"]*"' "$OUT/ui.xml" | grep -v 'content-desc=""' | head -6 | tr '\n' ' ')"; MISS=$((MISS+1)); return 1; cp "$OUT/ui.xml" "$OUT/rejected/NOTAT_$name.xml" 2>/dev/null; BAD=$((BAD+1)); return 1
}

# The app must own the whole display. At tablet sizes the activity can end up
# in a freeform window over the launcher, which produced a frame of the app
# drawer in an earlier run. Compare the root node bounds with the display.
assert_fullscreen() {
  local w h root bx by
  read -r w h < <(timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    END { if (ow != "") print ow, oh; else print pw, ph }')
  dump_ui
  # The display root node always matches the display, which is why this check
  # passed on run 50963073024 while every tablet frame had the app in a window
  # over the launcher, launcher icons and all. Check the app's own node and
  # that no launcher package is in the tree at all.
  if grep -q 'package="com.google.android.apps.nexuslauncher"' "$OUT/ui.xml"; then
    echo "::error::the launcher is on screen behind the app: not fullscreen"
    cp "$OUT/ui.xml" "$OUT/rejected/LAUNCHER_fullscreen.xml" 2>/dev/null
    BAD=$((BAD+1)); return 1
  fi
  root=$(grep -o '<node [^>]*>' "$OUT/ui.xml" | grep -F "package=\"$PKG\"" | head -1 | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"')
  bx=$(printf '%s' "$root" | sed -E 's/.*\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\].*/\3/')
  by=$(printf '%s' "$root" | sed -E 's/.*\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\].*/\4/')
  if [ "${bx:-0}" = "$w" ] && [ "${by:-0}" = "$h" ]; then echo "fullscreen ok ${w}x${h}"; return 0; fi
  echo "::error::app not fullscreen: root ${bx}x${by} vs display ${w}x${h}"
  BAD=$((BAD+1)); return 1
}

# Return to the home screen: BACK until the home marker is on screen. One BACK
# is not enough when the quiz is two routes deep, and a missed return makes
# every later tab tap miss silently.
go_home() {
  local marker="$1" i=0
  while [ "$i" -lt 4 ]; do
    dump_ui
    if grep -q -F -- "$marker" "$OUT/ui.xml"; then return 0; fi
    timeout 60 adb shell input keyevent KEYCODE_BACK; sleep 2
    ensure_app || true
    i=$((i + 1))
  done
  echo "MISSED go_home (marker '$marker')"; MISS=$((MISS+1)); return 1
}

# Tap a point given in uiautomator (override) space. Whether `input tap` wants
# override or physical coordinates differs by device image, so try the
# override point first and, if nothing on screen changed, try the converted
# one. Whichever works is recorded in tap-space.log.
tap_point() {
  local ox="$1" oy="$2" label="${3:-point}" sx sy px py before after
  read -r sx sy < <(phys_scale)
  px=$(awk -v x="$ox" -v s="$sx" 'BEGIN{printf "%d", x*s}')
  py=$(awk -v y="$oy" -v s="$sy" 'BEGIN{printf "%d", y*s}')
  before=$(ui_sig)
  timeout 60 adb shell input tap "$ox" "$oy"; sleep 2; dump_ui
  after=$(ui_sig)
  if [ "$before" != "$after" ]; then echo "$label: override coords worked" >> "$OUT/tap-space.log"; return 0; fi
  echo "$label: override unchanged, trying physical" >> "$OUT/tap-space.log"
  timeout 60 adb shell input tap "$px" "$py"; sleep 2; dump_ui
  after=$(ui_sig)
  if [ "$before" != "$after" ]; then echo "$label: physical coords worked" >> "$OUT/tap-space.log"; return 0; fi
  echo "$label: neither coordinate space changed the screen" >> "$OUT/tap-space.log"
  return 1
}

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
  # A start that does not bring the app up means it is dying on launch, not
  # that the last tap was wrong. Force-stop, start once more, and if it is
  # still gone stop the walk: the run that kept going took 98 shots of the
  # launcher and called them the app.
  adbq shell am force-stop "$PKG" >/dev/null 2>&1; sleep 2
  timeout 90 adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 8
  focus=$(timeout 60 adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus || true)
  if printf '%s' "$focus" | grep -q "$PKG"; then return 0; fi
  DEAD=$((DEAD + 1))
  echo "app will not come to the foreground ($DEAD)"
  if [ "$DEAD" -ge 3 ]; then
    echo "::error::the app cannot be brought to the foreground three times; stopping the walk rather than capturing the launcher"
    exit 4
  fi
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
  local bad
  for bad in "free" "Free" "FREE" "مجان" "gratis" "Gratis" "GRATIS" "price" "Price" "سعر" "discount" "Discount" "offer" "Offer" "Go Pro" "Upgrade" "اشترك" "Pro is active" "Pro مفعّل" "Test Ad" "No ad manager" "لا يوجد مدير" "RoidNet"; do
    if grep -q -F -- "$bad" "$OUT/ui.xml"; then
      echo "::error::$name: screen text contains banned '$bad'"
      cp "$OUT/ui.xml" "$OUT/rejected/BANNED_$name.xml" 2>/dev/null
      BAD=$((BAD+1)); return 1
    fi
  done
  timeout 90 adb exec-out screencap -p > "$OUT/$name.png" 2>/dev/null
  cp "$OUT/ui.xml" "$OUT/$name.xml" 2>/dev/null
  sd=$(identify -format '%[fx:standard_deviation]' "$OUT/$name.png" 2>/dev/null || true)
  if [ -z "$sd" ]; then
    # A gate that cannot measure is not a passing gate: every frame in the last
    # run reported sd=n/a, which means the flat-frame check never ran at all.
    echo "::error::$name: flat-frame check could not run (identify missing)"; BAD=$((BAD+1))
  elif awk -v v="$sd" 'BEGIN{exit !(v < 0.03)}'; then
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
      echo "tap '$needle' -> $xy"
      tap_point "${xy%% *}" "${xy##* }" "$needle" && return 0
      return 1
    fi
  done < <(printf '%s\n' "$cands" | tr '|' '\n')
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
  echo "MISSED: never reached '$expect' (via: $cands)"; MISS=$((MISS + 1)); return 1
}
tap_frac() {
  local w h x y sx sy
  read -r w h < <(timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    END { if (ow != "") print ow, oh; else print pw, ph }')
  read -r sx sy < <(phys_scale)
  x=$(awk -v w="$w" -v f="$1" 'BEGIN{printf "%d", w*f}')
  y=$(awk -v h="$h" -v f="$2" 'BEGIN{printf "%d", h*f}')
  echo "tap frac $1,$2 -> $x $y"
  tap_point "$x" "$y" "frac-$1-$2" || true
}
set_size() { adbq shell wm size "$1" >/dev/null 2>&1; adbq shell wm density "$2" >/dev/null 2>&1; sleep 3; }

# Does the screen contain any of the |-separated candidates? transition()
# depends on this, and on this branch it was called without ever being defined:
# every transition "failed", restarted the app and reported a blocking error,
# and the walk after it was fiction.
need_any() {
  local cands="$1" c
  dump_ui
  while IFS= read -r c; do
    [ -z "$c" ] && continue
    if grep -q -F -- "$c" "$OUT/ui.xml"; then return 0; fi
  done < <(printf '%s\n' "$cands" | tr '|' '\n')
  return 1
}

# Display size in the space uiautomator reports: the override when one is set.
screen_dims() {
  timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    END { if (ow != "") print ow, oh; else print pw, ph }'
}

# Scroll down until a label is in the UI tree, checking after every swipe.
# Fixed pixel swipes at fixed coordinates were what failed to reach the
# case-study chip: the swipe has to be a fraction of the display, and the
# result has to be checked, or the walk scrolls straight past its target.
scroll_to() {
  local label="$1" max="${2:-6}" i=0 W H before after sx sy
  while [ "$i" -lt "$max" ]; do
    dump_ui
    if grep -q -F -- "$label" "$OUT/ui.xml"; then echo "found '$label' after $i swipe(s)"; return 0; fi
    read -r W H < <(screen_dims)
    before=$(ui_sig)
    timeout 60 adb shell input swipe $((W / 2)) $((H * 3 / 4)) $((W / 2)) $((H * 3 / 8)) 500 >/dev/null 2>&1
    sleep 2
    dump_ui
    after=$(ui_sig)
    if [ "$before" = "$after" ]; then
      # Override and physical spaces can differ on this image: retry in the
      # converted space before concluding the page does not scroll.
      read -r sx sy < <(phys_scale)
      timeout 60 adb shell input swipe \
        "$(awk -v v=$((W / 2)) -v s="$sx" 'BEGIN{printf "%d", v*s}')" \
        "$(awk -v v=$((H * 3 / 4)) -v s="$sy" 'BEGIN{printf "%d", v*s}')" \
        "$(awk -v v=$((W / 2)) -v s="$sx" 'BEGIN{printf "%d", v*s}')" \
        "$(awk -v v=$((H * 3 / 8)) -v s="$sy" 'BEGIN{printf "%d", v*s}')" 500 >/dev/null 2>&1
      sleep 2
    fi
    i=$((i + 1))
  done
  dump_ui
  if grep -q -F -- "$label" "$OUT/ui.xml"; then echo "found '$label' after $i swipe(s)"; return 0; fi
  echo "not found after $i swipes: '$label'"
  return 1
}
restart_app() {
  adbq shell am force-stop "$PKG" >/dev/null 2>&1; sleep 1
  timeout 90 adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1; sleep 7
  ensure_app || true
}


# Tap the top-right icon of the app bar (the settings gear). Its label is not
# always exposed and its y position depends on the app bar height, which is not
# the same fraction of the screen on a phone and on a tablet: on the tablet the
# fixed 0.084 fraction landed below the app bar, settings never opened, and the
# walk then pressed BACK out of the app.

# A state change is not done until the screen shows the state it claims. Every
# transition that matters goes through this: it taps, asserts the destination,
# and on a miss restarts the app and tries once more. A transition that still
# fails is a blocking problem, not a note, because everything after it would be
# captured on the wrong screen and labelled as the right one.
transition() {
  local label="$1" expect="$2"; shift 2
  local a=0
  while [ "$a" -lt 2 ]; do
    "$@" || true
    sleep 2
    if need_any "$expect" >/dev/null 2>&1; then echo "ok $label -> '$expect'"; return 0; fi
    a=$((a + 1))
    echo "transition $label: not at '$expect' (attempt $a)"
    restart_app
  done
  echo "::error::transition $label never reached '$expect'"
  BAD=$((BAD + 1)); return 1
}

tap_top_right() {
  local dims xy
  dump_ui
  dims=$(timeout 60 adb shell wm size | tr -d '\r' | awk '/Override size/{split($3,b,"x"); print b[1], b[2]; f=1} /Physical size/{split($3,a,"x"); pw=a[1]; ph=a[2]} END{if(!f) print pw, ph}')
  xy=$(python3 - "$OUT/ui.xml" "$dims" <<'PYX'
import sys, re
xml = open(sys.argv[1], encoding='utf-8', errors='replace').read()
w, h = [int(v) for v in sys.argv[2].split()]
best = None
for n in re.findall(r'<node [^>]*>', xml):
    if 'clickable="true"' not in n:
        continue
    m = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
    if not m:
        continue
    x1, y1, x2, y2 = map(int, m.groups())
    cy = (y1 + y2) / 2
    if cy > h * 0.15:
        continue
    cx = (x1 + x2) // 2
    if best is None or cx > best[0]:
        best = (cx, int(cy))
if best:
    print(best[0], best[1])
PYX
)
  if [ -z "$xy" ]; then echo "MISS: no clickable in the app bar"; return 1; fi
  echo "tap top-right -> $xy"
  tap_point "${xy%% *}" "${xy##* }" "top-right" || true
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
    SUBMIT="تحقق|أرسل|أظهر الإجابة"; WHY="لماذا كل إجابة"; FLAG_MARK="السؤال 1 من"; FLAG_TITLE="الأسئلة المعلّمة"
    CASE_STUDY="دراسات حالة الجيل الجديد"; WEAK_DRILL="درّب أضعف موضوع عندي"; SETTINGS_HDR="اللغة"; EXAM_TOTAL="من 25"; START_ROUND="ابدأ هذه الجولة"
  else
    START_PRACTICE="Start practice"; Q1="Question 1 of"; EXAM="Mock exam"; EXAM_FACT="computer adaptive"
    REVIEW="Mistakes"; REVIEW_T="Mistakes review"; PROGRESS="Progress"; READY="Your readiness"; LANG_PICK="English"
    SUBMIT="Check|Submit|Show answer"; WHY="Why each answer"; FLAG_MARK="Question 1 of"; FLAG_TITLE="Flagged questions"
    CASE_STUDY="Next-Gen case studies"; WEAK_DRILL="Train my weakest topic"; SETTINGS_HDR="Language"; EXAM_TOTAL="of 25"; START_ROUND="Start this round"
  fi
  adbq shell pm clear "$PKG" >/dev/null 2>&1
  set_size 1290x2796 480
  restart_app
  shot "${LANG}_onboarding"
  tap_any "Skip|تخطي" || true
  sleep 9
  restart_app
  # Switch the language BEFORE checking the home waypoint. pm clear resets the
  # app to the device language, so the Arabic home check ran against an English
  # home and reported a missed waypoint on every Arabic pass.
  # The gear sits at the top-right of the app bar on a phone but not at the
  # same fraction on a tablet, so find it by its label first.
  transition "${LANG}_settings" "Language|اللغة" tap_any "Settings|الإعدادات" || transition "${LANG}_settings_retry" "Language|اللغة" tap_top_right
  tap_any "$LANG_PICK" || { if [ "$LANG" = "ar" ]; then tap_frac 0.49 0.214; else tap_frac 0.23 0.214; fi; }
  sleep 3
  dump_ui
  if grep -q -F -- "$SETTINGS_HDR" "$OUT/ui.xml"; then echo "language ok: $LANG"; else echo "MISSED: settings not in $LANG"; MISS=$((MISS+1)); fi
  ensure_app || true
  adbq shell input keyevent KEYCODE_BACK; sleep 2
  ensure_app || true
  restart_app
  check_screen "$START_PRACTICE" "${LANG}_home_first"

  for S in $SIZES; do
    PX="${S%%:*}"; DPI="${S##*:}"
    TAG="${LANG}_${PX}"
    echo "----- $TAG at $(date -u +%H:%M:%S) -----"
    set_size "$PX" "$DPI"
    restart_app
    assert_fullscreen || { adbq shell am force-stop "$PKG" >/dev/null 2>&1; sleep 2; restart_app; assert_fullscreen || true; }
    check_screen "$START_PRACTICE" "${TAG}_10_home"
    if want quiz; then
    tap_until "$START_PRACTICE" "$Q1" || true
    sleep 2
    shot "${TAG}_20_quiz" "$Q1"
    tap_frac 0.5 0.55
    shot "${TAG}_21_quiz_selected" "$Q1"
    tap_any "$SUBMIT" || true
    sleep 2
    shot "${TAG}_22_rationale" "$WHY"
    # Four real attempts, so progress is a reader partway through and not a
    # fresh install. Ten finishes the room, and a finished room can no longer
    # be entered, which is what stopped the next-gen and weakest-drill walks.
    for i in $(seq 1 6); do
      # The Next button sits below the rationale, outside the scroll viewport:
      # tap_any cannot see it until the page is scrolled down. Without this
      # swipe the loop re-answers the same question and nothing is recorded,
      # which is what left progress at zero.
      adb shell input swipe 500 1800 500 900 400; sleep 1
      tap_any "Next|التالي" || true; sleep 2
      case $((i % 4)) in 0) AY=0.500 ;; 1) AY=0.573 ;; 2) AY=0.646 ;; 3) AY=0.719 ;; esac
      tap_frac 0.5 "$AY" || true; sleep 1
      tap_any "$SUBMIT" || true; sleep 1
    done
    go_home "$START_PRACTICE" || true
    tap_until "$EXAM" "$EXAM_FACT" || true
    shot "${TAG}_30_exam" "$EXAM_FACT"
    tap_any "Start mock exam|ابدأ الاختبار التجريبي" || true
    sleep 2
    tap_any "Start|ابدأ" || true
    sleep 4
    shot "${TAG}_31_exam_running" "$EXAM_TOTAL"
    # Answer the whole exam so the result screen has answers in it, and keep
    # every question as a candidate frame: the select-all-that-apply items sit
    # deeper in the round and cannot be identified from the walk alone.
    for i in $(seq 1 25); do
      case $((i % 4)) in 0) AY=0.500 ;; 1) AY=0.573 ;; 2) AY=0.646 ;; 3) AY=0.719 ;; esac
      tap_frac 0.5 "$AY" || true; sleep 1
      shot "${TAG}_31e_$i" || true
      # Same below-the-fold Next as in the room loop: scroll before tapping.
      adb shell input swipe 500 1800 500 900 400; sleep 1
      tap_any "Next|التالي" || true; sleep 2
    done
    shot "${TAG}_32_exam_result" || true
    if grep -q -F -e "Your score" -e "نتيجتك" "$OUT/ui.xml" 2>/dev/null; then shot "${TAG}_33_exam_score" || true; fi
    adbq shell input keyevent KEYCODE_BACK; sleep 2
    go_home "$START_PRACTICE" || true
    tap_until "$REVIEW" "$REVIEW_T" || true
    shot "${TAG}_40_review" "$REVIEW_T"
    tap_until "$PROGRESS" "$READY" || true
    shot "${TAG}_50_progress" "$READY"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_51_progress_scrolled" "$READY"
    fi
    if want nextgen; then
    go_home "$START_PRACTICE" || true
    # The case-study chip is below the fold and its position depends on the
    # display, so scroll until it is on screen and check after every swipe.
    if scroll_to "$CASE_STUDY" 6; then
      tap_any "$CASE_STUDY" || true
      sleep 3
      transition "${TAG}_13_nextgen_open" "$Q1" tap_any "$START_ROUND|Start|ابدأ" || true
      shot "${TAG}_13_nextgen" "$Q1"
    else
      echo "MISSED: the case-study chip never appeared"; MISS=$((MISS + 1))
    fi
    # Walk deeper into the next-gen room: keep every question as a candidate.
    for i in $(seq 1 10); do
      case $((i % 4)) in 0) AY=0.500 ;; 1) AY=0.573 ;; 2) AY=0.646 ;; 3) AY=0.719 ;; esac
      tap_frac 0.5 "$AY" || true; sleep 1
      tap_any "Check|Submit|Show answer|تحقق|أرسل|أظهر الإجابة" || true; sleep 1
      shot "${TAG}_13n_$i" || true
      tap_any "Next|التالي" || true; sleep 1
    done
    go_home "$START_PRACTICE" || true
    if scroll_to "$WEAK_DRILL" 6; then
      tap_any "$WEAK_DRILL" || true
      sleep 3
      transition "${TAG}_14_weak_open" "$Q1" tap_any "$START_ROUND|Start|ابدأ" || true
      shot "${TAG}_14_weak" "$Q1"
    else
      echo "MISSED: the weakest-topic chip never appeared"; MISS=$((MISS + 1))
    fi
    go_home "$START_PRACTICE" || true
    tap_until "$REVIEW" "$REVIEW_T" || true
    shot "${TAG}_41_flagged" "$FLAG_TITLE"
    fi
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
echo "--- totals: $(ls "$OUT" | wc -l) files, $BAD blocking problems, $MISS missed steps, $(ls "$OUT/rejected" | wc -l) rejected ---"
# A missed screen is reported, not fatal: the set is assembled from what was
# captured. Only a banned word, a flat frame or a lost foreground fails the run,
# because those mean a frame exists that must not be used.
if [ "$BAD" -gt 0 ]; then exit 1; fi
exit 0
