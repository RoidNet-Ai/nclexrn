# nclexrn store set, captured from a running build

Every app screen in these images is a screenshot of the release APK (1.4.1+7)
running on an Android emulator (API 34, x86_64), taken with
`adb exec-out screencap` at 1290x2796. Nothing here is drawn from a widget
test or a mock.

- Capture run: GitHub Actions 50882422736, harness `tool/store_shots.sh`.
- The app screen is pasted whole at its own aspect ratio. No crop.
- Headlines, captions, header, search and feature graphic are composed around
  those captures; they add no app UI.

## Counts

| Surface | en | ar |
| --- | --- | --- |
| apple/ 1290x2796 | 9 | 9 |
| small/ 1179x2556 | 9 | 9 |
| play/ 1080x1920 | 8 | 8 |
| play7/ 1200x1920 | 8 | 8 |
| play10/ 1600x2560 | 8 | 8 |
| play/*/feature.png 1024x500 | 1 | 1 |
| play/*/icon-512x512.png | 1 | 1 |
| promotional/*/header.png 3840x1646 | 1 | 1 |
| promotional/*/search.png 3840x2560 | 1 | 1 |

Apple accepts 3 to 10 per size, so 9 is within limits. It is 9 rather than 10
because three more screens exist in the app but their captured state carries
wording the batch rules forbid, and a tenth frame was not invented to fill the
slot.

## Screens used, and the ones that are missing

Used: onboarding, question, question with the answer marked, rationale,
rationale scrolled, mock exam, mistakes review, progress, progress scrolled.

Not used, with the reason:
- home and every room card: print "Free 252/728", "Locked 476" and
  "51 free of 147 questions".
- settings: prints "Developed by RoidNet", "More apps from RoidNet",
  "roidnet.com".
- paywall: carries plan prices.
- next-gen case study, weakest-topic drill, flagged review: the walk did not
  reach them in this run; they are the next three to add.

## Numbers in the copy

728 questions is the bank size per language, asserted in the app's
test/bank_test.dart. The mock exam frame says 25 questions in 40 minutes,
which is what the app's mock screen shows.
