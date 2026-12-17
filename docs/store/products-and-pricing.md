# Products and pricing — nclexrn

Product ids (code: lib/core/billing/billing.dart):
- pro_weekly (subscription, weekly) $2.99
- pro_monthly (subscription, monthly) $7.99
- pro_yearly (subscription, yearly) $54.99
- pro_lifetime (non-consumable) $79.99
- pro_yearly_discount (subscription, yearly) $39.99 — welcome offering
- pro_lifetime_discount (non-consumable) $59.99 — welcome offering

Play ids: com.roidnet.nclexrn.pro_weekly:weekly,
com.roidnet.nclexrn.pro_monthly:monthly,
com.roidnet.nclexrn.pro_yearly:yearly,
com.roidnet.nclexrn.pro_yearly_discount:yearly-discount,
lifetime ids without base plan. Apple ids: com.roidnet.nclexrn.pro_*.
RevenueCat: entitlement `pro`, offering `default`
($rc_weekly/$rc_monthly/$rc_yearly/$rc_lifetime), offering `welcome`
(yearly/lifetime discount). See tools/revenuecat/rc_align.py.

Status 2026-12-17: NOT created in Play/Apple/RevenueCat yet — the app has
no store records and no RevenueCat project that we could verify (the
registered RevenueCat connector key returns 401; CI secret route needs a
project id). Do not submit until products exist and match in all three,
with prices read back. Nothing was published for the owner's APK test.
