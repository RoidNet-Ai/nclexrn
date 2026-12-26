#!/usr/bin/env python3
"""Compose nclexrn iPad store frames (2048x2732) from real emulator captures.

Design (2026-12-26 iPad pass): centred Almarai eyebrow/headline/caption on the
app teal, a wide tablet frame whose screen is the capture cropped at the
first long empty band (whole rows only, never a severed card, bottom nav and
the empty lower half of the tablet layout are cropped away), and feature
pills filling the space between device and caption so no frame is half empty.
No price/free/discount wording anywhere; Latin digits only.

Usage: compose_store_frames.py sheet <en|ar> <capture-dir> <out-dir> ipad
Captures named <lang>_2048x2732_<slot>.png (TRIM_BOTTOM px taskbar trimmed).
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_BOLD = os.environ.get("FONT_BOLD", os.path.join(HERE, "assets/fonts/Almarai-Bold.ttf"))
FONT_REG = os.environ.get("FONT_REG", os.path.join(HERE, "assets/fonts/Almarai-Regular.ttf"))
W, H = 2048, 2732
ORANGE = (242, 105, 92)
WHITE = (255, 255, 255)
INK = (11, 42, 44)
PILLS = {
    "en": ["728 questions", "Next-Gen practice", "Timed mock exam",
           "A rationale for every option", "Mistakes review", "Readiness tracking"],
    "ar": ["728 سؤالًا", "أسئلة الجيل الجديد", "اختبار تجريبي بوقت",
           "تعليل لكل خيار", "مراجعة الأخطاء", "تابع جاهزيتك"],
}


def font(path, size):
    return ImageFont.truetype(path, int(size))


def text_w(draw, text, fnt, rtl):
    b = draw.textbbox((0, 0), text, font=fnt,
                      direction="rtl" if rtl else "ltr",
                      language="ar" if rtl else None)
    return b[2] - b[0], b


def fit(draw, path, text, max_w, max_size, rtl):
    size = max_size
    while size > 30:
        fnt = font(path, size)
        if text_w(draw, text, fnt, rtl)[0] <= max_w:
            return fnt
        size -= 4
    return font(path, 30)


def draw_centred(draw, text, fnt, ink_top, fill, rtl):
    w, b = text_w(draw, text, fnt, rtl)
    draw.text(((W - w) // 2 - b[0], ink_top - b[1]), text, font=fnt, fill=fill,
              direction="rtl" if rtl else "ltr", language="ar" if rtl else None)


def background():
    top, bottom = (4, 92, 98), (7, 122, 126)
    img = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(img)
    for y in range(H):
        t = y / H
        d.line([(0, y), (W, y)],
               fill=tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    # diagonal light wedge + faint arcs, matching the phone set
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    od.polygon([(0, 0), (760, 0), (0, 620)], fill=(255, 255, 255, 16))
    od.polygon([(W, H), (W - 700, H), (W, H - 560)], fill=(0, 0, 0, 26))
    for r in (900, 1250, 1600):
        od.ellipse([W - r, -r // 2, W + r, r], outline=(255, 255, 255, 22), width=3)
        od.ellipse([-r, H - r, r, H + r // 2], outline=(255, 255, 255, 18), width=3)
    img.paste(Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB"), (0, 0))
    return img


def content_crop(cap):
    """Crop at the first long empty band below the content (whole rows)."""
    small = cap.resize((256, max(1, cap.height * 256 // cap.width)))
    px = small.load()
    w, h = small.size
    bg = px[w // 2, h - 2]
    empty = []
    for y in range(h):
        n = 0
        for x in range(w):
            p = px[x, y]
            if abs(p[0] - bg[0]) + abs(p[1] - bg[1]) + abs(p[2] - bg[2]) > 36:
                n += 1
                if n > 2:
                    break
        empty.append(n <= 2)
    scale = cap.height / h
    y = int(h * 0.30)
    while y < h:
        if empty[y]:
            end = y
            while end < h and empty[end]:
                end += 1
            if (end - y) * scale >= 300:
                return cap.crop((0, 0, cap.width, min(cap.height, int(y * scale) + 56)))
            y = end
        else:
            y += 1
    return cap


def compose(capture_path, out_path, cfg, lang):
    rtl = lang == "ar"
    cap = Image.open(capture_path).convert("RGB")
    trim = int(os.environ.get("TRIM_BOTTOM", "120"))
    if trim and cap.height > trim + 400:
        cap = cap.crop((0, 0, cap.width, cap.height - trim))
    cap = content_crop(cap)

    img = background()
    d = ImageDraw.Draw(img)
    f_eye = fit(d, FONT_BOLD, cfg["eyebrow"], 1500, 96, rtl)
    draw_centred(d, cfg["eyebrow"], f_eye, 58, ORANGE, rtl)
    head_size = 168
    while head_size > 60:
        f_head = font(FONT_BOLD, head_size)
        if all(text_w(d, line, f_head, rtl)[0] <= 1840 for line in cfg["head"]):
            break
        head_size -= 6
    y = 196
    for line in cfg["head"]:
        draw_centred(d, line, f_head, y, WHITE, rtl)
        y += int(head_size * 1.18)

    # device: wide frame, screen = cropped capture at its own aspect
    frame_x, frame_y, frame_w, bezel = 144, 616, 1760, 44
    screen_w = frame_w - 2 * bezel
    screen_h = int(round(screen_w * cap.height / cap.width))
    max_screen_h = 1760
    if screen_h > max_screen_h:  # very tall content: shrink to fit, centred
        screen_w = int(round(max_screen_h * cap.width / cap.height))
        screen_h = max_screen_h
        frame_w = screen_w + 2 * bezel
        frame_x = (W - frame_w) // 2
    frame_h = screen_h + 2 * bezel
    cap_top = 2548
    gap_h0 = cap_top - 36 - (frame_y + frame_h + 44)
    pill_rows = 2 if gap_h0 >= 300 else (1 if gap_h0 >= 130 else 0)
    pill_h = 124 if gap_h0 >= 560 else 104
    pills_total = pill_rows * pill_h + max(0, pill_rows - 1) * 36
    block_h = frame_h + (44 + pills_total if pill_rows else 0)
    frame_y = 616 + max(0, (cap_top - 36 - 616 - block_h) // 2)
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [frame_x, frame_y + 26, frame_x + frame_w, frame_y + frame_h + 26],
        radius=92, fill=(0, 0, 0, 90))
    img.paste(Image.alpha_composite(img.convert("RGBA"),
                                    shadow.filter(ImageFilter.GaussianBlur(28))).convert("RGB"), (0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([frame_x, frame_y, frame_x + frame_w - 1, frame_y + frame_h - 1],
                        radius=92, fill=INK)
    screen = cap.resize((screen_w, screen_h), Image.LANCZOS)
    mask = Image.new("L", (screen_w, screen_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, screen_w - 1, screen_h - 1],
                                           radius=56, fill=255)
    img.paste(screen, (frame_x + bezel, frame_y + bezel), mask)
    d = ImageDraw.Draw(img)

    f_cap = fit(d, FONT_REG, cfg["cap"], 1800, 84, rtl)
    draw_centred(d, cfg["cap"], f_cap, cap_top, WHITE, rtl)

    # feature pills fill the gap between device and caption
    gap_top = frame_y + frame_h + 44
    gap_h = cap_top - 36 - gap_top
    pills = PILLS[lang]
    rows = pill_rows
    if rows:
        per = 3
        chosen = pills[:per * rows]
        f_pill = font(FONT_BOLD, 62 if pill_h > 110 else 54)
        row_gap = 36
        total_h = rows * pill_h + (rows - 1) * row_gap
        py = gap_top + max(0, (gap_h - total_h) // 2)
        for r in range(rows):
            row = chosen[r * per:(r + 1) * per]
            widths = [text_w(d, t, f_pill, rtl)[0] + 118 for t in row]
            total_w = sum(widths) + 36 * (len(row) - 1)
            if total_w > 1900:  # shrink type until the row fits
                f_pill = fit(d, FONT_BOLD, max(row, key=len), 520, 54, rtl)
                widths = [text_w(d, t, f_pill, rtl)[0] + 118 for t in row]
                total_w = sum(widths) + 36 * (len(row) - 1)
            px = (W - total_w) // 2
            for t, pw in zip(row, widths):
                d.rounded_rectangle([px, py, px + pw, py + pill_h], radius=pill_h // 2,
                                    fill=(255, 255, 255))
                cx = px + pw - 54 if rtl else px + 54
                cy = py + pill_h // 2
                d.ellipse([cx - 27, cy - 27, cx + 27, cy + 27], fill=(7, 122, 126))
                d.line([(cx - 12, cy), (cx - 3, cy + 10), (cx + 14, cy - 12)],
                       fill=WHITE, width=7, joint="curve")
                d.text((px + pw // 2 + (-34 if rtl else 34), cy), t,
                       font=f_pill, fill=INK, anchor="mm",
                       direction="rtl" if rtl else "ltr",
                       language="ar" if rtl else None)
                px += pw + 36
            py += pill_h + row_gap
    img.save(out_path)
    print(out_path, "crop", cap.size, "screen", screen_w, screen_h, "gap", gap_h)


def main():
    if len(sys.argv) < 5 or sys.argv[1] != "sheet":
        print(__doc__)
        sys.exit(2)
    lang, src_dir, out_dir = sys.argv[2], sys.argv[3], sys.argv[4]
    cfg = json.load(open(os.environ.get(
        "CREATIVE", os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                 "creative-nclexrn.json"))))
    os.makedirs(out_dir, exist_ok=True)
    missing = []
    for i, c in enumerate(cfg[lang], 1):
        candidates = [c["capture"]] + c.get("alt_captures", [])
        cap = None
        for name in candidates:
            for pat in ("%s_2048x2732_%s.png" % (lang, name),
                        "%s_*_%s.png" % (lang, name)):
                import glob
                hits = sorted(glob.glob(os.path.join(src_dir, pat)))
                if hits:
                    cap = hits[0]
                    break
            if cap:
                break
        if not cap:
            missing.append((i, candidates))
            print("MISSING capture for frame %02d %s" % (i, candidates))
            continue
        compose(cap, os.path.join(out_dir, "%s.png" % c["cap_file"]), c, lang)
    if missing:
        print("MISSING_FRAMES", missing)
        sys.exit(1)


if __name__ == "__main__":
    main()
