#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Draw nclexrn's six composed store graphics from set_config.py.

The six - the Play feature graphic and the Apple promotional header and search
creative, in English and Arabic - were drawn once by a script nobody kept. That
is why they could not be re-shot when their copy had to change, and why one of
them shipped "252 free across the patient rooms" long after the rule said store
art carries no free claim.

So the copy lives in set_config.py, the layout lives here, and the copy gates run
before a pixel is drawn. Two modes:

    --check   run the gates over the config and stop; no drawing, no fonts.
    --out D   draw the six under D, in the paths set_config declares.

Layout numbers are measured from the shipped images in 1/3840ths of the canvas
width, so one layout serves 1024x500, 3840x1646 and 3840x2560 unchanged: the
feature graphic and the search creative are the header's design at another size,
which is how they were drawn in the first place.

The typeface is the app's own Almarai, from assets/fonts, because the sheet and
the app share one identity and because a font that has to be found on the
machine is how a frame becomes unregenerable. Nothing here needs the shared
sheet's assets: this file is self-contained apart from the gates.
"""
import argparse
import importlib.util
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
APP_ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
FONTS = os.path.join(APP_ROOT, "assets", "fonts")

# Design units: the header is 3840 wide and every number below was measured on
# the shipped header, then divided by 3840.
MARGIN = 240 / 3840
LABEL_Y = 230 / 1646
LABEL_SIZE = 92 / 3840
HEAD_Y = 470 / 1646
HEAD_STEP = 248 / 1646
HEAD_SIZE = 262 / 3840
SUB_Y = 1010 / 1646
SUB_STEP = 126 / 1646
SUB_SIZE = 132 / 3840
SMALL_Y = 1290 / 1646
SMALL_SIZE = 96 / 3840
PHONE_X = 2360 / 3840
PHONE_TOP = 120 / 1646


def font(size, weight="bold"):
    name = "Almarai-Bold.ttf" if weight == "bold" else "Almarai-Regular.ttf"
    return ImageFont.truetype(os.path.join(FONTS, name), max(8, int(size)))


def background(W, H, top, bottom):
    """The vertical wash, plus the faint grid the set has always carried."""
    img = Image.new("RGB", (W, H), bottom)
    d = ImageDraw.Draw(img)
    for y in range(H):
        t = y / max(1, H - 1)
        col = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        d.line([(0, y), (W, y)], fill=col)
    step = max(24, int(W / 26))
    grid = tuple(max(0, int(c - 6)) for c in bottom)
    for x in range(0, W, step):
        d.line([(x, 0), (x, H)], fill=grid, width=1)
    for y in range(0, H, step):
        d.line([(0, y), (W, y)], fill=grid, width=1)
    return img


def sparkle(d, x, y, r, colour):
    """A four-point star: two long points, two short, the set's own motif."""
    w = max(1, r // 5)
    d.polygon([(x, y - r), (x + w, y - w), (x + r * 0.6, y), (x + w, y + w),
               (x, y + r), (x - w, y + w), (x - r * 0.6, y), (x - w, y - w)],
              fill=colour)


def phone(screen, width):
    """The capture in a phone shell, the same shape the sheet's artkit draws."""
    bezel = max(6, int(width * 0.016))
    inner = screen.resize((width - 2 * bezel,
                           int(screen.height * (width - 2 * bezel) / screen.width)),
                          Image.LANCZOS)
    body = Image.new("RGB", (width, inner.height + 2 * bezel), (18, 32, 34))
    mask = Image.new("L", body.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, body.width - 1, body.height - 1],
                                           radius=int(width * 0.08), fill=255)
    body.paste(inner, (bezel, bezel))
    out = Image.new("RGB", body.size, (255, 255, 255))
    out.paste(body, (0, 0), mask)
    return out, mask


def draw_one(W, H, palette, lang, copy, shot, accent, ink, bar):
    top, bottom = palette
    img = background(W, H, top, bottom)
    d = ImageDraw.Draw(img)
    sparkle(d, int(W * 0.055), int(H * 0.16), int(W * 0.012), accent)
    sparkle(d, int(W * 0.50), int(H * 0.30), int(W * 0.008), accent)
    sparkle(d, int(W * 0.60), int(H * 0.86), int(W * 0.010), accent)

    rtl = lang == "ar"
    x = int(W * (1 - MARGIN) if rtl else W * MARGIN)
    anchor = "rm" if rtl else "lm"

    d.text((x, int(H * LABEL_Y)), copy["brand"], font=font(W * LABEL_SIZE),
           fill=ink, anchor=anchor)
    # The stack flows rather than sitting at fixed heights: Arabic's descenders
    # are deeper than the Latin's, and a fixed sub height put the subline
    # through the last headline line in the Arabic frames.
    y = int(H * HEAD_Y)
    for line in copy["title_lines"]:
        d.text((x, y), line, font=font(W * HEAD_SIZE), fill=ink, anchor=anchor)
        y += int(H * HEAD_STEP)
    y = max(int(H * SUB_Y), y + int(H * SUB_STEP * 0.25))
    for line in copy["sub_lines"]:
        d.text((x, y), line, font=font(W * SUB_SIZE, "regular"), fill=ink, anchor=anchor)
        y += int(H * SUB_STEP)
    d.text((x, max(int(H * SMALL_Y), y + int(H * SUB_STEP * 0.6))),
           copy["small"], font=font(W * SMALL_SIZE, "regular"), fill=ink, anchor=anchor)

    body, mask = phone(shot, int(W * 0.29))
    px = int(W * PHONE_X) if not rtl else int(W * (0.02))
    py = int(H * PHONE_TOP)
    shadow = Image.new("RGB", body.size, (200, 220, 214))
    img.paste(shadow, (px + int(W * 0.006), py + int(W * 0.006)), mask)
    img.paste(body, (px, py), mask)

    d.rectangle([0, H - max(6, int(W * 0.006)), W, H], fill=bar)
    return img


def load_config():
    spec = importlib.util.spec_from_file_location(
        "set_config", os.path.join(HERE, "set_config.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def load_gates():
    root = os.environ.get("SHEET_DIR") or os.path.abspath(
        os.path.join(APP_ROOT, "..", "roidnet-workflows"))
    path = os.path.join(root, "store-sheet")
    if not os.path.isdir(os.path.join(path, "sheet")):
        raise SystemExit("the shared sheet is not at %s - set SHEET_DIR" % path)
    sys.path.insert(0, path)
    from sheet import gates  # noqa: E402
    return gates


def colours(cfg):
    """The app's colour constants, by name, from the files set_config names.

    A line may carry two colours when it is `dark ? <dark> : <light>`; the art
    wears the light theme, so the second one wins there.
    """
    import re
    have = {}
    for rel in cfg.PALETTE_FILES:
        path = os.path.join(APP_ROOT, rel)
        if not os.path.exists(path):
            continue
        for line in open(path, encoding="utf-8"):
            hexes = re.findall(r"Color\(0xFF([0-9A-Fa-f]{6})\)", line)
            if not hexes:
                continue
            m = re.match(r"\s*(?:static const (?:Color )?)?(\w+)\s*[:=]", line)
            if not m:
                continue
            pick = hexes[1] if ("dark ?" in line and len(hexes) > 1) else hexes[0]
            have.setdefault(m.group(1), tuple(int(pick[i:i + 2], 16) for i in (0, 2, 4)))
    out = {}
    for key in ("top", "bottom", "pill", "accent", "ink"):
        name = cfg.PALETTE[key]
        if name not in have:
            raise SystemExit("palette constant %r is not in this app's theme" % name)
        out[key] = have[name]
    return out


def check(cfg, gates):
    problems = []
    for fn, arg in ((gates.no_price_claims, cfg.as_frames()),
                    (gates.no_price_claims_in_brand, cfg.as_brand())):
        try:
            res = fn(arg)
        except TypeError:
            problems.append("%s could not read the config's shape" % getattr(fn, "__name__", fn))
            continue
        if res:
            problems.extend(res if isinstance(res, (list, tuple)) else [res])
    if problems:
        for p in problems:
            print("REFUSED:", p)
        raise SystemExit(1)
    print("copy gates: clean")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    cfg = load_config()
    gates = load_gates()
    if a.check:
        check(cfg, gates)
        return 0
    if not a.out:
        ap.error("give --check or --out DIR")
    check(cfg, gates)
    pal = colours(cfg)
    written = []
    for lang in ("en", "ar"):
        shot = Image.open(os.path.join(APP_ROOT, cfg.CAPTURE.format(lang=lang))).convert("RGB")
        for kind, size in cfg.SIZES.items():
            W, H = size
            img = draw_one(W, H, (pal["top"], pal["bottom"]), lang, cfg.COPY[lang],
                           shot, pal["accent"], pal["ink"], pal["accent"])
            p = os.path.join(a.out, cfg.OUT[lang][kind])
            os.makedirs(os.path.dirname(p), exist_ok=True)
            img.save(p, "PNG", compress_level=3)
            written.append(p)
    for p in written:
        print(p)
    return 0


if __name__ == "__main__":
    sys.exit(main())
