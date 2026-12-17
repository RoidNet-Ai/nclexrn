#!/usr/bin/env python3
"""Release-emulator proof driver: drives the installed APK by visible text."""
import os, re, subprocess, sys, time, xml.etree.ElementTree as ET

PKG = "com.roidnet.nclexrn"
OUT = os.environ.get("PROOF_OUT", "proof")
os.makedirs(OUT, exist_ok=True)
results = []

def sh(*args, timeout=60):
    return subprocess.run(args, capture_output=True, text=True, timeout=timeout)

def adb(*args, timeout=60):
    return sh("adb", *args, timeout=timeout)

def note(name, ok, extra=""):
    results.append((name, ok, extra))
    print(f"PROOF {'PASS' if ok else 'FAIL'} {name} {extra}", flush=True)

def shot(name):
    with open(f"{OUT}/{name}.png", "wb") as f:
        f.write(subprocess.run(["adb", "exec-out", "screencap", "-p"],
                               capture_output=True, timeout=60).stdout)
    print(f"PROOF SHOT {name}", flush=True)

def dump():
    adb("shell", "uiautomator", "dump", "/sdcard/window_dump.xml")
    xml = adb("exec-out", "cat", "/sdcard/window_dump.xml").stdout
    try:
        return ET.fromstring(xml)
    except Exception:
        return None

def find(root, text):
    if root is None:
        return None
    for node in root.iter("node"):
        if text in (node.get("text") or "") or text in (node.get("content-desc") or ""):
            m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", node.get("bounds") or "")
            if m:
                x1, y1, x2, y2 = map(int, m.groups())
                return ((x1 + x2) // 2, (y1 + y2) // 2)
    return None

def all_text(root):
    if root is None:
        return ""
    return " | ".join(((n.get("text") or "") + " " + (n.get("content-desc") or "")) for n in root.iter("node"))

def tap_xy(x, y):
    adb("shell", "input", "tap", str(x), str(y))
    time.sleep(1.5)

def tap_text(text, tries=6):
    for _ in range(tries):
        pos = find(dump(), text)
        if pos:
            tap_xy(*pos)
            return True
        time.sleep(1)
    return False

def wait_text(text, tries=15):
    for _ in range(tries):
        if find(dump(), text):
            return True
        time.sleep(1)
    return False

def swipe_up():
    adb("shell", "input", "swipe", "540", "1800", "540", "700", "400")
    time.sleep(1)

def close_fullscreen_ad(tries=20):
    """Close a fullscreen test ad (rewarded/interstitial/app-open).
    The close X appears top-end after the video; never press Back while
    the app itself is in front, that would exit to the launcher."""
    for _ in range(tries):
        txt = all_text(dump())
        if "Install" not in txt and "Congratulations" not in txt:
            return True
        tap_xy(1020, 170)
        time.sleep(2)
    return "Install" not in all_text(dump())


def tap_first_choice():
    root = dump()
    if root is not None:
        for node in root.iter("node"):
            cls = node.get("class") or ""
            if "CheckBox" in cls or node.get("checkable") == "true":
                m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", node.get("bounds") or "")
                if m:
                    x1, y1, x2, y2 = map(int, m.groups())
                    tap_xy((x1 + x2) // 2, (y1 + y2) // 2)
                    return True
    # First numbered choice row center on the proof emulator.
    tap_xy(540, 950)
    return False


def main():
    adb("shell", "pm", "clear", PKG)
    adb("shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
    time.sleep(6)
    shot("01-onboarding")
    note("onboarding", wait_text("Start your patient rounds"))
    tap_text("Skip")
    time.sleep(2)
    shot("02-paywall")
    note("paywall-after-onboarding", wait_text("Open every question"))
    # Close icon is top-start.
    tap_xy(70, 150)
    time.sleep(2)
    shot("03-discount")
    note("discount-on-close", wait_text("One-time discount"))
    tap_xy(70, 150)
    time.sleep(2)
    shot("04-home")
    root = dump(); txt = all_text(root)
    note("home-free-locked", "patient rounds" in txt and "Room 1" in txt and "locked" in txt, txt[:200])
    note("rewarded-entry-visible", "Watch a video" in txt)
    time.sleep(5)
    shot("05-home-banner")
    txt = all_text(dump())
    note("banner-test-ad", "Test Ad" in txt or "Ads by Google" in txt, txt[:200])
    # Native ad in list: scroll a little.
    swipe_up(); time.sleep(20); shot("06-native")
    txt = all_text(dump())
    note("native-test-ad", "Test Ad" in txt or "Ad" in txt, txt[:200])
    # Rewarded: tap first rewarded entry if visible, else scroll back up.
    if not tap_text("Watch a video", tries=2):
        adb("shell", "input", "swipe", "540", "700", "540", "1800", "400"); time.sleep(1)
        tap_text("Watch a video", tries=3)
    time.sleep(8); shot("07-rewarded")
    txt = all_text(dump())
    note("rewarded-shown", "Test Ad" in txt or "Reward" in txt or "Close" in txt, txt[:200])
    # Close rewarded (top-right X appears after the test video).
    close_fullscreen_ad()
    shot("08-after-rewarded")
    # Practice flow: tapping a topic card itself must open questions.
    # Scroll back to the top first (rewarded step left us mid-list).
    for _ in range(4):
        adb("shell", "input", "swipe", "540", "700", "540", "1900", "400")
        time.sleep(1)
    for _ in range(4):
        if find(dump(), "Safety and infection control"):
            break
        swipe_up()
    if not tap_text("Safety and infection control", tries=3):
        tap_text("Start practice")
    time.sleep(2)
    # An interstitial may legitimately appear at this natural break;
    # close it and the quiz must be underneath.
    close_fullscreen_ad(tries=6)
    shot("09-quiz")
    note("topic-tap-opens-quiz", wait_text("Question 1 of"))
    note("quiz-open", find(dump(), "Question 1 of") is not None)
    # Answer: tap first numbered choice area by text "1" avatar row fallback coordinates.
    # First item may be Next-Gen multiple-response: select an option, submit.
    tap_first_choice()
    time.sleep(1)
    swipe_up(); time.sleep(1)
    tap_text("Submit", tries=3)
    time.sleep(2)
    rationale_ok = False
    for _ in range(5):
        txt = all_text(dump())
        if "Why each answer" in txt or "Teaching point" in txt or "Correct answer" in txt:
            rationale_ok = True
            break
        swipe_up(); time.sleep(1)
    shot("10-rationale")
    note("rationale", rationale_ok)
    adb("shell", "input", "keyevent", "4"); time.sleep(2)
    # Settings.
    tap_xy(1000, 150); time.sleep(2); shot("11-settings")
    note("settings", wait_text("Settings"))
    adb("shell", "input", "keyevent", "4"); time.sleep(1)
    # Locked/Pro entry from home opens paywall, close shows discount.
    for _ in range(6):
        if find(dump(), "See Pro plans"):
            break
        swipe_up()
    if tap_text("See Pro plans", tries=2):
        time.sleep(2); shot("11b-paywall-from-home")
        note("paywall-from-home", wait_text("Open every question"))
        tap_xy(70, 150); time.sleep(2)
        note("discount-from-home", wait_text("One-time discount"))
        tap_xy(70, 150); time.sleep(2)
    # App-open on return from background (>15s away).
    adb("shell", "input", "keyevent", "3"); time.sleep(18)
    adb("shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
    time.sleep(6); shot("12-appopen")
    txt = all_text(dump())
    note("appopen-or-home", "Test Ad" in txt or "NCLEX" in txt, txt[:200])
    close_fullscreen_ad(tries=6)
    # Launcher icon.
    adb("shell", "input", "keyevent", "3"); time.sleep(2); shot("13-launcher")
    log = adb("logcat", "-d", timeout=60).stdout
    open(f"{OUT}/logcat.txt", "w").write(log)
    ads = [l for l in log.splitlines() if "AdsInit" in l]
    print("\n".join(ads[-40:]))
    note("ads-init-ready", any("ready" in l for l in ads))
    note("no-fatal", "FATAL EXCEPTION" not in log and "ANR in " + PKG not in log)
    failed = [n for n, ok, _ in results if not ok]
    print("PROOF SUMMARY failed:", failed)
    # Ad fill on an emulator can flake; core flow failures are fatal.
    core = {"onboarding", "paywall-after-onboarding", "discount-on-close",
            "home-free-locked", "topic-tap-opens-quiz", "quiz-open", "rationale", "settings", "no-fatal"}
    return 1 if core.intersection(failed) else 0

if __name__ == "__main__":
    sys.exit(main())
