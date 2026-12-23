#!/usr/bin/env python3
"""Compose store screenshots from real emulator captures (proof/*.png):
framed phone screen, centered readable headline, Latin digits.
Usage: python3 tool/store_shots.py proof docs/store/screenshots
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

SRC, OUT = sys.argv[1], sys.argv[2]
# (capture, en headline, ar headline)
SHOTS = [
    ("04-home.png", "Patient rounds\n728 questions, 252 free", "جولة المرضى\n728 سؤالًا، 252 مجانيًا"),
    ("09-quiz.png", "Tap a room\nquestions start", "اضغط على الغرفة\nلتبدأ الأسئلة"),
    ("10-rationale.png", "A reason for\nevery answer", "سبب واضح\nلكل إجابة"),
    ("02-paywall.png", "Pro opens\neverything", "Pro يفتح\nكل شيء"),
    ("11-settings.png", "English and\nArabic", "عربي\nوإنجليزي"),
    ("01-onboarding.png", "Next-Gen\nselect all that apply", "أسئلة الجيل الجديد\nاختر كل ما ينطبق"),
]

def font(size, bold=True):
    for p in ["assets/fonts/Almarai-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

def draw_headline(d, cx, cy, text, fnt, fill, spacing):
    """Draw a headline one line at a time, each line in its own direction.

    A headline that mixes Arabic and English used to take one direction for the
    whole block, decided by whether any Arabic was present, so an English line
    under an Arabic one was laid out right to left and its trailing punctuation
    landed at the start of the line. Direction belongs to the line, not to the
    headline.
    """
    lines = text.split("\n")
    lh = int(fnt.size * 1.2) + spacing
    top = cy - (len(lines) - 1) * lh / 2
    for i, line in enumerate(lines):
        rtl = any("\u0600" <= c <= "\u06ff" for c in line)
        d.text((cx, top + i * lh), line, font=fnt, fill=fill, anchor="mm",
               direction="rtl" if rtl else None,
               language="ar" if rtl else None)


def compose(cap, headline, path, w=1290, h=2796):
    img = Image.new("RGB", (w, h), (7, 94, 99))
    d = ImageDraw.Draw(img)
    for (cx, cy, r) in [(w-100, 200, 420), (80, h-300, 480)]:
        d.ellipse([cx-r, cy-r, cx+r, cy+r], fill=(255, 122, 102))
    draw_headline(d, w//2, 260, headline, font(104), "white", 18)
    shot = Image.open(cap).convert("RGB")
    sw = int(w * 0.78); sh = int(shot.height * sw / shot.width)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    x, y = (w - sw)//2, 560
    d.rounded_rectangle([x-14, y-14, x+sw+14, y+sh+14], radius=56, fill="white")
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw, sh], radius=44, fill=255)
    img.paste(shot, (x, y), mask)
    img.save(path)
    print(path)

for lang in ("en", "ar"):
    os.makedirs(f"{OUT}/{lang}", exist_ok=True)
    for i, (cap, en, ar) in enumerate(SHOTS, 1):
        src = os.path.join(SRC, cap)
        if os.path.exists(src):
            compose(src, en if lang == "en" else ar,
                    f"{OUT}/{lang}/{i:02d}.png")
        else:
            print("missing capture", src)
# Feature graphic 1024x500 (Play) from home capture.
home = os.path.join(SRC, "04-home.png")
if os.path.exists(home):
    for lang, text in [("en", "NCLEX RN Prep 2027\n728 questions, 252 free"),
                       ("ar", "NCLEX RN Prep 2027\n728 سؤالًا، 252 مجانيًا")]:
        img = Image.new("RGB", (1024, 500), (7, 94, 99))
        d = ImageDraw.Draw(img)
        draw_headline(d, 512, 250, text, font(64), "white", 14)
        img.save(f"{OUT}/feature-{lang}.png")
        print(f"{OUT}/feature-{lang}.png")
