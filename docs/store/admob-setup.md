# AdMob setup — nclexrn

Verified 2026-12-17: no AdMob app exists for nclexrn on either platform
(account audit run 49981828536, 100 apps). Creation via API/MCP is
permission-blocked on this account (provision run 49981896982:
"The caller does not have permission"), the known Google limited-access
gate. No units were created by Muse.

Owner action (AdMob console, once): create 2 manual apps named `nclexrn`
(Android + iOS), each with 5 units: Banner, Interstitial, App Open,
Native, Rewarded. Then set repo/org secrets:
ADMOB_APP_ID_ANDROID, ADMOB_BANNER_ANDROID, ADMOB_REWARDED_ANDROID,
ADMOB_INTERSTITIAL_ANDROID, ADMOB_APP_OPEN_ANDROID, ADMOB_NATIVE_ANDROID
(and iOS equivalents + ios/Flutter/AdMob.xcconfig ADMOB_APP_ID).
Until then the shipped APK has ads wired but off (empty ids collapse),
and the release-proof workflow proves all five formats with Google test
ids only. Link the apps to the stores after publication; set up the UMP
consent form in the AdMob console.
