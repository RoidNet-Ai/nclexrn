# MEASUREMENTS - nclexrn store art

Hand-written geometry for this app. The fleet rules live in
`roidnet-workflows/checks/store-art-rules.md`; this file records what they need
to know about nclexrn and what does not apply here.

## The documented capture passes

These are the only sizes this app's sets are shot at. A re-shoot that changes
frames nobody meant to touch means the pass moved, not the app.

Sizes checked against Apple's own specification on 2026-12-22
(https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications/):

- iPhone with Dynamic Island, large display: 1260x2736, **1290x2796**, 1320x2868.
- iPhone with Dynamic Island, medium display: **1179x2556**, 1206x2622.
- iPad 13" (and 12.9"): 2064x2752, **2048x2732**.

All three sizes this app uses are on Apple's list. The fleet rules document's
line "Apple is 1170x2900 everywhere" is not: 1170x2532 is the only 1170-wide
iPhone size Apple accepts, and no 2900-tall size exists in any class. Any set
rendered at 1170x2900 is at a size App Store Connect does not accept.

| Set | Size | Source |
| --- | --- | --- |
| Apple iPhone (large) | 1290x2796 | issue #15 spec, capture run 50942920076 |
| Apple iPhone (small) | 1179x2556 | issue #15 spec |
| Apple iPad | 2048x2732 | issue #15 spec, capture runs 50963073024 / 51056650591 / 51085014912 |
| Play phone | 1080x1920 | issue #15 spec |
| Play feature graphic | 1024x500 | issue #15 spec |

## Geometry, tablet set (`store/art/emulator-2026-12-22/ipad/`)

- Canvas 2048x2732. Bezel frame rect (307,700)-(1741,2600), bezel 54px,
  inner screen rect (361,754)-(1687,2546).
- Eyebrow ink top 70, headline ink top 230, headline step 200, caption ink top 2612.
- The capture is resized into the screen rect, so the drawn capture width equals
  the rect width by construction and the too-narrow-card failure cannot occur.
- The bottom 120px of every tablet capture is the Android 13 taskbar, outside the
  app window. It is trimmed (`TRIM_BOTTOM=120`) and nothing else is cropped.

## Which fleet rules bite here, and which do not

- Rule 1 (no crop inside a paragraph): does not bite on this geometry. Nothing is
  cropped except the system taskbar strip, which sits below the app's own
  navigation bar; the capture is scaled whole into the screen rect, so every card
  in a frame is the app's own complete screen, not a crop of one. The strip was
  checked at 1:1 on the bottom edge in both languages.
- Rule 2 (documented size): bites, and the sizes are the table above. nclexrn
  keeps its art under `store/art/`, not `store/screenshots/`, so a checker that
  looks for `store/screenshots/RULES.md` will not find this repo's rules copy.
- Rule 3 (declared count): bites. `tool/creative-nclexrn.json` declares 10 frames
  per language; the iPad set holds 10 files per language, the Apple set 10, the
  Play set 10. A render that dies mid-set leaves fewer files than declared, and
  that is the failure this count catches.
- `checks/card_fill.py`: does not apply, see the notes file. The equivalent guard
  is the aspect check.
