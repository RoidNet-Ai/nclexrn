# Products and pricing — nclexrn

Product ids (code: lib/core/billing/billing.dart):
- pro_weekly (subscription, weekly) $2.99
- pro_monthly (subscription, monthly) $7.99
- pro_yearly (subscription, yearly) $54.99
- pro_lifetime (non-consumable) $79.99
- Discount yearly $39.99 — welcome offering (Play
  pro_yearly_discount, Apple pro_yearly_offer)
- Discount lifetime $59.99 — welcome offering (Play
  pro_lifetime_discount, Apple pro_lifetime_offer; the plain discount
  ids are burned on App Store Connect, empty V1-only records)

Play ids: com.roidnet.nclexrn.pro_weekly:weekly,
com.roidnet.nclexrn.pro_monthly:monthly,
com.roidnet.nclexrn.pro_yearly:yearly,
pro_yearly_discount:yearly-discount,
lifetime ids without base plan. Apple ids: com.roidnet.nclexrn.pro_*.
RevenueCat: entitlement `pro`, offering `default`
($rc_weekly/$rc_monthly/$rc_yearly/$rc_lifetime), offering `welcome`
(yearly/lifetime discount). See tools/revenuecat/rc_align.py.

Status 2026-12-17 (live-verified):
- RevenueCat CREATED via CI provision run 49986318526: project
  `proj8bf26cf9` (nclexrn), Play app `app65442ec7d4`, iOS app
  `app27f5a6f527`, entitlement `pro` (`entle3ed5597da`) with all 12
  products attached, offering `default` (`ofrngba20ffd19d`:
  $rc_weekly/$rc_monthly/$rc_yearly/$rc_lifetime), offering `welcome`
  (`ofrng6e60393885`: yearly/lifetime discount). Play service-account and
  ASC subscription credentials pushed from CI secrets (200).
- BLOCKER: RevenueCat public SDK keys (goog_/appl_) are not exposed by
  API v2. Owner reads them once from the RevenueCat dashboard and stores
  repo secrets RC_ANDROID_KEY / RC_IOS_KEY. Until then the shipped APK
  has no SDK key: paywall shows "plans not available", paid content stays
  fail-closed, free tier stays open. No real prices can be shown yet.
- Google Play: no app record for com.roidnet.nclexrn (404, store-state
  run 49986048953). App Store Connect: no app for the bundle id (200,
  total 0). So Play/Apple products and prices do not exist yet; create
  the store apps first, then the 6 products at the prices above, then
  read back and match against RevenueCat before any submission.
- Nothing was published/submitted; awaiting the owner's APK test.
