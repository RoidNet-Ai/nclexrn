# -*- coding: utf-8 -*-
"""nclexrn's six composed store graphics, in one config.

The six images that are not app captures - the Play feature graphic and the
Apple promotional header and search creative, each in English and Arabic - were
drawn once by a script nobody kept. That is why they could not be re-shot when
their copy had to change, and why one of them shipped the words "252 free across
the patient rooms" long after the rule said store art carries no free claim.

Copy lives here; the layout lives in render_six.py; the copy gates run before a
pixel is drawn. Nothing in this file draws.

    python3 store/screenshots/tools/render_six.py --check      # gates only
    python3 store/screenshots/tools/render_six.py --out store/art/current
"""

# The app's own colour constants, in the order the art needs them. The names are
# read out of these files, never typed as hex here: a name that no longer exists
# stops the render rather than letting the art wear another app's colours.
PALETTE_FILES = ("lib/core/config/app_config.dart",
                 "lib/core/theme/app_theme.dart")

PALETTE = {
    "top": "primaryContainer",          # 0xFFD9F2EE
    "bottom": "scaffoldBackgroundColor",  # 0xFFFBFEFE
    "pill": "seed",                     # 0xFF0E7C7B
    "accent": "accent",                 # 0xFFFF7A66
    "ink": "ink",                       # 0xFF123B3C
}

# The copy, per locale. No price, no free claim, no ranking claim: the gates
# refuse them before anything is drawn. The tier is described in the listing's
# own description, where it can be checked; the art carries the count.
COPY = {
    "en": {
        "brand": "NCLEX RN ROUNDS",
        "title_lines": ["728 practice", "questions"],
        "sub_lines": ["across the patient rooms"],
        "small": "Arabic and English practice",
    },
    "ar": {
        "brand": "تحضير NCLEX-RN",
        "title_lines": ["728 سؤالًا", "للتدريب"],
        "sub_lines": ["عبر غرف المرضى"],
        "small": "عربي وإنجليزي",
    },
}

# The sizes already shipping, not new choices.
SIZES = {
    "feature": (1024, 500),
    "header": (3840, 1646),
    "search": (3840, 2560),
}

# Where each of the six is written, relative to the store art root.
OUT = {
    "en": {"feature": "play/en/feature.png",
           "header": "promotional/en/header.png",
           "search": "promotional/en/search.png"},
    "ar": {"feature": "play/ar/feature.png",
           "header": "promotional/ar/header.png",
           "search": "promotional/ar/search.png"},
}

# The capture the phone mock shows: the app's own home screen, in the graphic's
# own language, from the app's capture pass.
CAPTURE = "test/screenshots/{lang}/04-home.png"


def _texts(lang):
    c = COPY[lang]
    return c["brand"], " ".join(c["sub_lines"]), " ".join(c["title_lines"]), c["small"]


def as_frames():
    """The copy in the shape sheet.gates.no_price_claims reads."""
    frames = []
    for lang in COPY:
        brand, sub, head, small = _texts(lang)
        frames.append({"lang": lang, "pill": brand, "sub": sub,
                       "lines": [[(head, True)]]})
        frames.append({"lang": lang, "pill": brand, "sub": small,
                       "lines": [[(brand, True)]]})
    return frames


def as_brand():
    """The brand copy in the shape sheet.gates.no_price_claims_in_brand reads."""
    return {"brand": {lang: {"name": COPY[lang]["brand"],
                             "tagline": " ".join(COPY[lang]["sub_lines"]),
                             "chips": [COPY[lang]["small"]]}
                      for lang in COPY}}
