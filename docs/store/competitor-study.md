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
  pro_lifetime $79.99; discount offer yearly $39.99 (Play pro_yearly_discount / Apple pro_yearly_offer),
  lifetime $59.99 (Play pro_lifetime_discount / Apple pro_lifetime_offer).
- One US base price; stores equalize other territories. Apply the same
  prices in Play, Apple and RevenueCat before submission.

## Identity differentiation (1.2.0+4, 2026-12-17)
Muhammad flagged that the six new apps looked alike (store-penalty risk)
and that tapping a question showed nothing. nclexrn now has its own
clinical identity, not a recolor: clean white + medical teal-green +
warm coral, programmatic ECG pulse, heart/stethoscope/cross icon drawn
for this app, and a patient-rounds home (rounds board with vitals pills,
Room 1-5 patient cards, Next-Gen case-study chart card, pill bottom bar
with monitor-heart progress). Onboarding and paywall use the same calm
clinical badge. The whole room card and the whole answer card are single
large tap targets; a tap answers/starts at once and never waits on
storage (widget test + release-emulator proof).

Fresh competitor check 2026-12-17 (search, vendor/comparison pages):
UWorld $139/30 days to $449/730 days, 2,600-3,100+ questions, no free
tier after the 7-day trial, self-assessments extra, dated desktop-port
mobile UI, sign-in-loop complaints; Archer $79/1 month, $129/3 months
QBank+CAT, 3,100+ questions, complaints about typos, shallow rationales,
crashes losing answers; Kaplan from $99 CAT+Qbank, $349-$399 full course;
Hurst QBank $109/30 days; NCLEX Mastery $19.99/month, 10 free/day.
Our honest edge stays: 35% of every topic free forever (68/199), +10 per
rewarded video, no account, offline, rationale for every option plus a
teaching point in English and Arabic, mistakes + flagged review,
weakest-room drill, lifetime option. We do NOT claim UWorld-size bank,
CAT, live classes or a pass guarantee; the bank is 199 and priced for it.
Sources: testprepinsight.com UWorld review (checked 2026-11-12),
bestnclexapps.com UWorld review, testpreppal.com Archer/UWorld app
reviews, testprepnerds.com best NCLEX courses, nurselicenseguide.com
comparison (checked 2026-12-12). Recheck prices before submission.


## Update 2026-12-17

Bank expanded from 199 to 299 questions per language (270 single-answer + 29 Next-Gen), 100 new original clinical-scenario questions across all 5 rooms, EN+AR with per-option rationales and teaching points. Free tier is now 103 questions (35% per room). Still smaller than UWorld/Archer banks (thousands); differentiation remains Arabic help, offline, per-option rationales, weakest-room drill, and price.

Update 2026-12-17 (1.4.0+6): bank expanded again from 299 to 728 questions
per language (664 single-answer + 64 Next-Gen select-all-that-apply), 429 new
original EN+AR items across all 5 rooms with per-option rationales and
teaching points. Free tier is now 252 questions (35% per room, capped at
100 per room). Per room totals: safety 147, basics 139, pharmacology 154,
priority/emergencies 147, exam/psychosocial 141. Still smaller than
UWorld/Archer banks (thousands) - no numeric superiority claim; the edge
remains Arabic help, patient-rounds identity, per-option rationales,
teaching points, weakest-room drill, offline use and price.
