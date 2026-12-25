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
#   6. A TAP BY FRACTION CANNOT FAIL. tap_frac sends coordinates and reports
#      success because it sent them, whether or not anything was under
#      them. The exam loop answered by fraction for two runs and landed 0
#      of 90 on three surfaces and 1 of 90 on the fourth, while the log
#      said nothing was wrong. Tap a node or do not call it a tap.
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
SENT=0
LANDED=0
ADV=0


# Signature of what is on screen, ignoring the status-bar clock, so a tap can
# be checked for having changed anything at all.
# A label match has to be inside an attribute VALUE. grep -F over the raw dump
# matches attribute names as well - every node carries checkable="false" and
# clickable="false" - so a search for "Check" or "click" matches the root node
# and every test built on it is true on every screen. That cost four runs in the
# pmpprep harness before the screen it kept showed the truth.
label_nodes() {
  grep -o '<node [^>]*>' "$OUT/ui.xml" 2>/dev/null \
    | grep -E "(text|content-desc)=\"[^\"]*$(printf '%s' "$1" | sed 's/[][\.*^$(){}?+|/]/\\&/g')"
}
label_has() {
  [ -n "$(label_nodes "$1")" ]
}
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
    if label_has "$m"; then echo "ok at $name"; return 0; fi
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
  root=$(grep -o '<node [^>]*>' "$OUT/ui.xml" | head -1 | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"')
  bx=$(printf '%s' "$root" | sed -E 's/.*\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\].*/\3/')
  by=$(printf '%s' "$root" | sed -E 's/.*\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\].*/\4/')
  if [ "${bx:-0}" = "$w" ] && [ "${by:-0}" = "$h" ]; then echo "fullscreen ok ${w}x${h}"; return 0; fi
  echo "::error::app not fullscreen: root ${bx}x${by} vs display ${w}x${h}"
  BAD=$((BAD+1)); return 1
}

# A frame is only usable if its last line of content ends above the navigation
# bar. A rationale that runs under the bar leaves a severed sentence at the
# bottom of the frame, which is the same defect as a cut card: it looks
# finished in the file and broken beside the app. The band checked here sits
# just above the bar; uniform background there means the content ended.
bottom_is_clear() {
  local f="$1" sd
  [ -f "$f" ] || return 1
  sd=$(convert "$f" -gravity south -crop 100%x60+0-40 +repage -colorspace Gray \
        -format "%[fx:standard_deviation]" info: 2>/dev/null)
  awk -v s="${sd:-1}" 'BEGIN{exit !(s < 0.02)}'
}

# Return to the home screen: BACK until the home marker is on screen. One BACK
# is not enough when the quiz is two routes deep, and a missed return makes
# every later tab tap miss silently.
go_home() {
  local marker="$1" i=0
  while [ "$i" -lt 4 ]; do
    dump_ui
    if label_has "$marker"; then return 0; fi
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
  SENT=$((SENT+1))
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
  return 1
}
# shot <name> [required marker, "a|b" for either] [forbidden marker]
# The forbidden marker is what tells two states of one screen apart. A gate that
# only asks for something both states carry cannot see the difference, which is
# how the Arabic "selected answer" frame came out identical to the "rationale"
# frame: both show the question, only one shows the rationale.
shot() {
  local name="$1" need="${2:-}" absent="${3:-}" sd m ok
  ensure_app || { echo "::error::$name: app not foreground"; BAD=$((BAD+1)); }
  dump_ui
  if [ -n "$need" ]; then
    ok=0
    while IFS= read -r m; do
      [ -z "$m" ] && continue
      if label_has "$m"; then ok=1; break; fi
    done < <(printf '%s\n' "$need" | tr '|' '\n')
    if [ "$ok" != 1 ]; then
      echo "::error::$name: screen does not contain '$need'"
      cp "$OUT/ui.xml" "$OUT/rejected/FAIL_$name.xml" 2>/dev/null
      timeout 90 adb exec-out screencap -p > "$OUT/rejected/$name.png" 2>/dev/null
      BAD=$((BAD+1)); return 1
    fi
  fi
  if [ -n "$absent" ]; then
    while IFS= read -r m; do
      [ -z "$m" ] && continue
      if label_has "$m"; then
        echo "::error::$name: screen already shows '$m', so this is not the state the slot promises"
        cp "$OUT/ui.xml" "$OUT/rejected/WRONGSTATE_$name.xml" 2>/dev/null
        timeout 90 adb exec-out screencap -p > "$OUT/rejected/$name.png" 2>/dev/null
        BAD=$((BAD+1)); return 1
      fi
    done < <(printf '%s\n' "$absent" | tr '|' '\n')
  fi
  local bad
  for bad in "free" "Free" "مجاني" "gratis" "Gratis" "price" "Price" "سعر" "Test Ad" "No ad manager" "لا يوجد مدير" "Developed by RoidNet"; do
    if label_has "$bad"; then
      echo "::error::$name: screen text contains banned '$bad'"
      cp "$OUT/ui.xml" "$OUT/rejected/BANNED_$name.xml" 2>/dev/null
      BAD=$((BAD+1)); return 1
    fi
  done
  timeout 90 adb exec-out screencap -p > "$OUT/$name.png" 2>/dev/null
  cp "$OUT/ui.xml" "$OUT/$name.xml" 2>/dev/null
  sd=$(identify -format '%[fx:standard_deviation]' "$OUT/$name.png" 2>/dev/null || true)
  if [ -n "$sd" ] && awk -v v="$sd" 'BEGIN{exit !(v < 0.03)}'; then
    echo "::error::$name: flat frame (sd=$sd)"; BAD=$((BAD+1))
  fi
  echo "shot $name (sd=${sd:-n/a})"
}
open_settings() {
  local x y
  tap_any "Settings|الإعدادات" >/dev/null 2>&1 || true
  sleep 2; dump_ui
  if label_has "Language" || label_has "اللغة"; then
    echo "settings open (label)"; return 0
  fi
  for y in 110 150 190; do
    for x in 1120 1170 1220 1265; do
      tap_point "$x" "$y" "gear sweep"
      sleep 2; dump_ui
      if label_has "Language" || label_has "اللغة"; then
        echo "settings open at $x,$y"; return 0
      fi
      ensure_app >/dev/null 2>&1 || restart_app
    done
  done
  echo "MISSED: settings never opened"; return 1
}
# Tap an answer option by its own label, not by a fraction of the screen.
# The options carry "1&#10;text" .. "4&#10;text" in content-desc, so the node is
# findable; the fraction taps the loop used before missed on both surfaces
# (0 answers landed in 90 attempts on the phone, 0 of 90 on the tablet) because
# the option rows sit at different heights on different questions and surfaces.
tap_option() {
  local b xy n
  dump_ui
  for n in 1 2 3 4; do
    b=$(grep -o "content-desc=\"${n}&#10;[^\"]*\"[^>]*bounds=\"\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]\"" "$OUT/ui.xml" | head -1 | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"')
    [ -z "$b" ] && continue
    xy=$(printf '%s' "$b" | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' | awk '{printf "%d %d", int(($1+$3)/2), int(($2+$4)/2)}')
    echo "tap option $n -> $xy"
    tap_point "${xy%% *}" "${xy##* }" "option $n" && return 0
  done
  echo "MISS: no answer option node with a position"
  return 1
}

tap_any() {
  local cands="$1" needle xy
  dump_ui
  while IFS= read -r needle; do
    [ -z "$needle" ] && continue
    # uiautomator writes the hierarchy as one line: split nodes first, or
    # every match returns the root node's bounds and taps screen centre.
    # A widget can report an empty rect: the node exists by label, its bounds are
    # [0,0][0,0], the centre computes to 0 0, and the tap lands in the corner of
    # the screen. The screen never changes, and every later step reports that it
    # could not reach its destination - which reads as a navigation problem when
    # it is a missing position. Refuse before tapping and say which label.
    node_bounds=$(label_nodes "$needle" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1)
    node_area=$(printf '%s' "$node_bounds" | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' | awk '{print ($3-$1)*($4-$2)}')
    if [ -n "$node_bounds" ] && [ "${node_area:-0}" -le 0 ]; then
      # Wording copied from budgetplanner tool/tablet_capture.sh (claude/play-tablet-shots,
      # 9b9a2da) so one grep finds this on every repo that taps by label.
      echo "NODE HAS NO POSITION for '$needle': it is on the page with an empty rect,"
      echo "  so a tap would land at the corner of the screen and the screen would be"
      echo "  blamed for a tap that never happened. Not tapping. This is the walk"
      echo "  being wrong, not the app, and it is not a miss either."
      echo "  bounds: $node_bounds"
      BAD=$((BAD+1)); continue
    fi
    xy=$(printf '%s' "$node_bounds" | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' | awk '{printf "%d %d", int(($1+$3)/2), int(($2+$4)/2)}')
    if [ -n "$xy" ]; then
      LANDED=$((LANDED+1))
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
    if label_has "$expect"; then echo "reached '$expect'"; return 0; fi
    i=$((i + 1)); echo "retry $i for '$expect'"
  done
  echo "MISSED: never reached '$expect' (via: $cands)"; MISS=$((MISS + 1)); return 1
}
screen_size() {
  timeout 60 adb shell wm size | tr -d '\r' | awk '
    /Override size/ { split($3,b,"x"); ow=b[1]; oh=b[2] }
    /Physical size/ { split($3,a,"x"); pw=a[1]; ph=a[2] }
    END { if (ow != "") print ow, oh; else print pw, ph }'
}
# Tap the first answer row by its own bounds in the dump, not by a fraction of
# the screen. A fraction is a guess about layout, and the layout mirrors in
# Arabic: 0.5,0.55 landed on the submit button there and marked the answer before
# the "selected" frame was taken. An answer row is a clickable node that is most
# of the width, is shorter than a quarter of the height, and sits inside the
# content area. The submit and next controls are excluded by their own labels.
tap_first_answer() {
  local w h xy
  read -r w h < <(screen_size)
  dump_ui
  xy=$(grep -o '<node [^>]*>' "$OUT/ui.xml" \
    | grep 'clickable="true"' \
    | grep -v -F -e 'Next' -e 'التالي' -e 'Check' -e 'Submit' -e 'Show answer' -e 'تحقق' -e 'أرسل' -e 'أظهر الإجابة' -e 'Start' -e 'ابدأ' \
    | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' \
    | sed -E 's/bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/' \
    | awk -v w="$w" -v h="$h" '{
        ww=$3-$1; hh=$4-$2;
        if (ww > w*0.55 && hh > 0 && hh < h*0.25 && $2 > h*0.12 && $4 < h*0.94)
          printf "%d %d %d\n", $2, int(($1+$3)/2), int(($2+$4)/2)
      }' \
    | sort -n | head -1 | awk '{print $2, $3}')
  if [ -z "$xy" ]; then echo "MISS: no answer row in the dump"; return 1; fi
  echo "answer row at ${xy}"
  tap_point "${xy%% *}" "${xy##* }" "answer-row"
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
    CASE_STUDY="دراسات"; WEAK_DRILL="درّب أضعف موضوع عندي"; SETTINGS_HDR="اللغة"; EXAM_TOTAL="من 25"; EXAM_SCORE="نتيجتك"
    NG_MARK="تدريب الجيل الجديد"
  else
    START_PRACTICE="Start practice"; Q1="Question 1 of"; EXAM="Mock exam"; EXAM_FACT="computer adaptive"
    REVIEW="Mistakes"; REVIEW_T="Mistakes review"; PROGRESS="Progress"; READY="Your readiness"; LANG_PICK="English"
    SUBMIT="Check|Submit|Show answer"; WHY="Why each answer"; FLAG_MARK="Question 1 of"; FLAG_TITLE="Flagged questions"
    CASE_STUDY="Next-Gen case studies"; WEAK_DRILL="Train my weakest topic"; SETTINGS_HDR="Language"; EXAM_TOTAL="of 25"; EXAM_SCORE="Your score"
    NG_MARK="Next-Gen practice"
  fi
  adbq shell pm clear "$PKG" >/dev/null 2>&1
  set_size 1290x2796 480
  restart_app
  shot "${LANG}_onboarding"
  tap_any "Skip|تخطي" || true
  sleep 9
  restart_app
  check_screen "$START_PRACTICE" "${LANG}_home_first"
  # The gear sits at the top-right of the app bar on a phone but not at the
  # same fraction on a tablet, so find it by its label first.
  # The gear is an unlabelled icon, and its position moves with the layout, so
  # the label lookup can miss and a single fixed tap can land on nothing. Sweep
  # the app bar and stop on the first tap that actually opens Settings.
  open_settings || transition "${LANG}_settings_retry" "Language|اللغة" tap_top_right
  tap_any "$LANG_PICK" || { if [ "$LANG" = "ar" ]; then tap_frac 0.49 0.214; else tap_frac 0.23 0.214; fi; }
  sleep 3
  dump_ui
  if label_has "$SETTINGS_HDR"; then echo "language ok: $LANG"; else echo "MISSED: settings not in $LANG"; MISS=$((MISS+1)); fi
  ensure_app || true
  adbq shell input keyevent KEYCODE_BACK; sleep 2
  ensure_app || true

  for S in $SIZES; do
    PX="${S%%:*}"; DPI="${S##*:}"
    TAG="${LANG}_${PX}"
    echo "----- $TAG at $(date -u +%H:%M:%S) -----"
    set_size "$PX" "$DPI"
    restart_app
    assert_fullscreen || { adbq shell am force-stop "$PKG" >/dev/null 2>&1; sleep 2; restart_app; assert_fullscreen || true; }
    check_screen "$START_PRACTICE" "${TAG}_10_home"
    tap_until "$START_PRACTICE" "$Q1" || true
    sleep 2
    shot "${TAG}_20_quiz" "$Q1"
    tap_first_answer || tap_frac 0.5 0.55
    sleep 1
    # Must have the question and must not yet have the rationale: the two states
    # of one screen, told apart by the one line only the marked state carries.
    shot "${TAG}_21_quiz_selected" "$Q1" "$WHY"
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
    # Advance by the question counter, not by counting taps. The loop used to
    # send 25 answer taps and call it 25 questions; the dumps showed the tablet
    # still on "Question 1 of 25" after the twenty-fifth, so the exam was never
    # completed and the score screen was never there to shoot. An answer counts
    # only when the counter moves; a miss retries by label.
    QNUM=1; TRIES=0; LANDED=0
    while [ "${QNUM:-1}" -lt 25 ] && [ "$TRIES" -lt 90 ]; do
      TRIES=$((TRIES+1))
      dump_ui
      if label_has "التالي" || label_has "Next"; then
        adb shell input swipe 500 1800 500 900 400; sleep 1
        tap_any "Next|التالي" || true
      else
        tap_option || true
      fi
      sleep 1
      shot "${TAG}_31e_$TRIES" || true
      dump_ui
      n=$(grep -oE '(Question|السؤال) [0-9]+ (of|من) 25' "$OUT/ui.xml" | head -1 | grep -oE '[0-9]+' | sed -n '1p')
      if [ -n "$n" ] && [ "$n" != "$QNUM" ]; then QNUM=$n; ADV=$((ADV+1)); fi
      echo "exam at question ${QNUM}, landed ${LANDED} of ${TRIES} attempts"
    done
    echo "--- exam totals: ${LANDED} answers landed in ${TRIES} attempts, question ${QNUM} of 25 ---"
    if [ "${QNUM:-1}" -lt 25 ]; then
      echo "::error::${TAG}: exam stopped at question ${QNUM} of 25 after ${TRIES} attempts, so the score screen cannot follow"
      BAD=$((BAD+1))
    fi
    # This slot used to be shot with no marker and a `|| true` behind it, so it
    # photographed the running exam and the set carried the same screen twice
    # with a different clock. Now it has to be the score screen or the slot is
    # named missing, once, in the run log.
    # Answering the last question leaves the exam running; the score screen is
    # behind whatever the app puts there. Do not assume the loop ended on it:
    # dump the screen and print every label it carries, so the next reader knows
    # what the post-exam state actually offers instead of inferring it.
    dump_ui
    echo "--- post-exam screen census ---"
    grep -o 'content-desc="[^"]*"' "$OUT/ui.xml" | sed 's/content-desc="//; s/"$//' | grep -v '^$' | sort -u | head -40
    echo "--- end census ---"
    tap_any "Finish|إنهاء|أنهِ|انهِ|إنهاء الاختبار|Submit|إرسال|Done|تم|Show results|عرض النتائج|النتيجة|عرض النتيجة|Results|See results|End exam" || true
    sleep 4
    if ! shot "${TAG}_32_exam_result" "$EXAM_SCORE"; then
      tap_any "Finish|إنهاء|أنهِ|انهِ|إنهاء الاختبار|Submit|إرسال|Done|تم|Show results|عرض النتائج|النتيجة|عرض النتيجة|Results|See results|End exam" || true
      sleep 6
      if ! shot "${TAG}_32_exam_result" "$EXAM_SCORE"; then
        echo "::warning::${TAG}_32_exam_result: score screen not reached after submitting, this language's set is one slot short"
        MISS=$((MISS+1))
      fi
    fi
    adbq shell input keyevent KEYCODE_BACK; sleep 2
    go_home "$START_PRACTICE" || true
    tap_until "$REVIEW" "$REVIEW_T" || true
    shot "${TAG}_40_review" "$REVIEW_T"
    tap_until "$PROGRESS" "$READY" || true
    shot "${TAG}_50_progress" "$READY"
    adb shell input swipe 500 1700 500 800 400; sleep 2
    shot "${TAG}_51_progress_scrolled" "$READY"
    go_home "$START_PRACTICE" || true
    adb shell input swipe 500 1700 500 900 400; sleep 2
    # The destination marker must be one only the Next-Gen screen carries: the
    # round counter ("السؤال 1 من") also matches the plain quiz screen, which made
    # the Arabic pass stop on an ordinary question card. The chip nextGen does not.
    if ! tap_until "$CASE_STUDY" "$NG_MARK"; then
      echo "--- case-study entry not found; home labels ---"
      grep -o 'content-desc="[^"]*"' "$OUT/ui.xml" | sed 's/content-desc="//; s/"$//' | grep -v '^$' | sort -u | head -30
      echo "--- end labels ---"
    fi
    tap_any "Start|ابدأ|Start this round|ابدأ هذه الجولة" || true
    sleep 2
    shot "${TAG}_13_nextgen" "$NG_MARK"
    # Walk deeper into the next-gen room: keep every question as a candidate.
    for i in $(seq 1 10); do
      case $((i % 4)) in 0) AY=0.500 ;; 1) AY=0.573 ;; 2) AY=0.646 ;; 3) AY=0.719 ;; esac
      tap_frac 0.5 "$AY" || true; sleep 1
      tap_any "Check|Submit|Show answer|تحقق|أرسل|أظهر الإجابة" || true; sleep 1
      shot "${TAG}_13n_$i" || true
      # Keep the first answered question whose rationale ends above the bar and
      # stop there: a condition on the picture, not on the index.
      if bottom_is_clear "$OUT/${TAG}_13n_$i.png"; then
        cp "$OUT/${TAG}_13n_$i.png" "$OUT/${TAG}_13n_clean.png"
        echo "next-gen rationale fits above the bar at step $i"
        break
      fi
      tap_any "Next|التالي" || true; sleep 1
    done
    go_home "$START_PRACTICE" || true
    adb shell input swipe 500 1700 500 900 400; sleep 2
    tap_until "$WEAK_DRILL" "$FLAG_MARK" || true
    tap_any "Start|ابدأ|Start this round|ابدأ هذه الجولة" || true
    sleep 2
    shot "${TAG}_14_weak" "$FLAG_MARK"
    go_home "$START_PRACTICE" || true
    tap_until "$REVIEW" "$REVIEW_T" || true
    shot "${TAG}_41_flagged" "$FLAG_TITLE"
  done
done

adbq shell wm size reset >/dev/null 2>&1
adbq shell wm density reset >/dev/null 2>&1
echo "--- taps: sent $SENT, landed on a node with a position $LANDED, exam answers that moved the counter $ADV ---"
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

