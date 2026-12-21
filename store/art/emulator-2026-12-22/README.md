# nclexrn store set (second pass)

Every app screen is a screenshot of release 1.4.1+7 running on an Android emulator, taken with adb screencap. No widget tests, no mocks. Capture run 50909248678 (phone job, success), harness tool/store_shots.sh.

## Counts

apple 1290x2796: 10 en, 10 ar
small 1179x2556: 10 en, 10 ar
play 1080x1920: 8 en, 8 ar
play7 1200x1920: 8 en, 8 ar
play10 1600x2560: 8 en, 8 ar
play feature 1024x500 and icon 512: 1 each per language
promotional header 3840x1646 and search 3840x2560: 1 each per language

Total 96 images. iPad 2048x2732 is not here yet: the tablet job failed in its Arabic pass and a corrected tablet run is in flight.

## Screens in store order

question; question with the answer marked; rationale; rationale scrolled; next-gen case study; mock exam; mock exam running; weakest-topic drill; mistakes review; progress.

Not used: home and room cards (Free 252/728, Locked 476, 51 free of 147); settings (Developed by RoidNet, roidnet.com); paywall (plan prices); flagged questions (empty state, the app has none).

728 questions per language, asserted in test/bank_test.dart. The mock frames say 25 questions in 40 minutes.
