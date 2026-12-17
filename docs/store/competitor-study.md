# Competitor study — nclexrn (checked 2026-12-17)

## Prices and size (vendor/comparison pages checked Dec 2026)
| Rival | Questions | Price |
|---|---|---|
| UWorld NCLEX-RN | 2,600-3,100+ | $139 / 30 days, $229 / 90 days, $449 / 730 days |
| Archer Review | 3,100+ | $89/month, $189 / 3 months |
| Kaplan | 2,500-3,800+ | from $99, full course $349-$399 |
| NCLEX Bootcamp | 2,800+ | $59 / month, $129 / 3 months |
| SimpleNursing | 8,000+ (nursing school + NCLEX) | $59.99/month |
| Pocket Prep NCLEX RN | ~900 premium | ~$25 premium (reviews) |
| Saunders NCLEX-RN app | book bank | $39.99 one-time (reviews) |

Sources: nurselicenseguide.com NCLEX prep comparison (checked 2026-12-12),
edutrion.com best NCLEX prep 2026, achievable.me Kaplan review,
nclexfirsttry.com comparison (checked 2026-11-30). Prices change; recheck
before store submission.

## Gaps from negative reviews, and how this app answers each
1. **Very expensive, short access, pay again after expiry** (UWorld/Archer/
   Kaplan/SimpleNursing reviews). Answer: 35% of every topic free forever
   (68 of 199 questions today), rewarded video opens +10 per topic, and Pro
   is far cheaper with a lifetime option that never expires.
2. **Login/account failures locking paying users out; "app is not primary
   access"** (UWorld reviews). Answer: no account at all. Questions are in
   the app, work offline, progress stays on device.
3. **Weak or half explanations; rationale does not match the answer**
   (Kaplan/Pocket Prep reviews). Answer: a rationale for EVERY option plus
   a teaching point after every question, in English and Arabic.
4. **Outdated or wrong content** (Pocket Prep reviews: aspirate before IM,
   wrong precautions). Answer: original questions checked against official
   sources (NCSBN 2026 test plan, CDC, NIH, MedlinePlus; cited in
   lib/core/questions.dart), non-affiliation + not-clinical-advice
   disclaimer in app and listings.
5. **Cannot retry only wrong questions; resets wipe progress; repeats**
   (Saunders/Pocket Prep reviews). Answer: Mistakes review keeps wrong
   items until answered correctly; per-topic readiness bars.
6. **No category choice / no SATA in paid bank** (Pocket Prep reviews).
   Answer: 5 topics with visible free/locked counts; 29 Next-Gen
   select-all-that-apply items with +/- partial credit in the bank.
7. **Crashes/freezing in long quizzes, no results** (Saunders/SimpleNursing
   reviews). Answer: small offline app, release-emulator proof in CI,
   results by topic after every session.
8. **English only.** Answer: full English + Arabic UI and question bank,
   Latin digits in both.

9. **Dead taps / freezing before feedback** (Muhammad's device test
   2026-12-17: tapping a topic/question showed nothing). Answer in
   1.1.1+3: topic cards start their 10 questions on tap with a clear play
   button, answer feedback is instant and never waits on storage, any
   question can be flagged for later review, Progress has a one-tap
   weakest-topic drill, and results include a full answer-by-answer
   review with teaching points. Proven by widget test + release-emulator
   topic-tap step in tool/proof.py.

## Honest limits (do not oversell)
- Bank is 199 questions per language (170 single + 29 Next-Gen), far
  smaller than UWorld/Archer/Kaplan. Listings state the real count and
  that the bank grows in updates. Price is set for this size.
- No CAT engine, no live classes, no pass guarantee. Mock is a fixed
  25-question practice quiz with an app-defined 70% target, labelled as
  not a prediction.

## Our prices (best value for this bank size)
- pro_weekly $2.99, pro_monthly $7.99, pro_yearly $54.99,
  pro_lifetime $79.99; discount offer pro_yearly_discount $39.99,
  pro_lifetime_discount $59.99.
- One US base price; stores equalize other territories. Apply the same
  prices in Play, Apple and RevenueCat before submission.
