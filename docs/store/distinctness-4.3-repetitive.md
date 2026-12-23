# Distinct store identity — nclexrn (2026-12-17)

Why: Muhammad ordered the six new exam apps made clearly different so
Google Play repetitive-content and Apple Guideline 4.3 (spam) review do
not see near-duplicate listings. This app's identity is clinical patient
rounds (PR #6, 1.2.0+4): white + medical teal-green + coral, ECG pulse,
heart/stethoscope/cross icon, rounds board with Room 1-5 patient cards,
Next-Gen case-study chart card. The store text now says the same thing
instead of a generic exam-prep title.

## Before -> after (character counts verified)
- Play title en-US (max 30): "NCLEX RN Prep 2027: Questions" (29)
  -> "NCLEX RN Rounds: 199 Qs" (23)
- Play title ar-SA (max 30): "NCLEX RN Prep 2027: Questions" (29, English
  in the Arabic listing) -> "NCLEX RN: جولات المرضى" (22)
- Play short en-US (max 80): generic question count
  -> "Patient-rounds NCLEX RN practice: 199 questions, Arabic help,
  rationales" (72)
- Play short ar-SA (max 80): -> patient-rounds + 199 + Arabic/English
  rationale wording (61)
- iOS name en-US / ar-SA (max 30): "NCLEX RN Prep 2027" (18)
  -> same distinctive names as Play (23 / 22)
- iOS subtitle en-US (max 30): "Questions + rationales" (22)
  -> "Arabic help + rationales" (24, no word repeated from the name)
- iOS subtitle ar-SA (max 30): "أسئلة مع تعليل" (14)
  -> "مساعدة عربية مع تعليل" (21, no word repeated from the name)
- iOS keywords: no longer repeat name/subtitle words; en 89/100,
  ar 65/100, no spaces after commas.

## Honest claims (bank is small)
199 original questions per language (170 single-answer + 29 Next-Gen
select-all-that-apply) is stated in the title, short description and
descriptions. No pass guarantee and no CAT claim anywhere; the
descriptions say plainly: not a CAT test, does not promise a pass,
mock 70% is a study guide, not a prediction. Competitors hold
thousands of questions (docs/store/competitor-study.md); we do not
claim their size.

## Disclaimer (both locales, Play + iOS descriptions, review notes)
Independent study app, not affiliated with or endorsed by NCSBN;
NCLEX is a registered trademark of NCSBN; all questions are original,
written for this app, not copied from any official exam; study aids
only, not clinical advice, not a substitute for official material.
Arabic listing carries the same disclaimer in Arabic.

## Icon and screenshots (verified in repo, 2026-12-17)
- Icon: assets/icon/icon.png 1024x1024 (heart/stethoscope/cross drawn
  for this app), adaptive foreground + iOS AppIcon set present.
- Screenshots: docs/store/screenshots/en 01-06 and ar 01-06,
  1290x2796, regenerated for the clinical-rounds identity in PR #6.
- Feature graphics: feature-en.png + feature-ar.png, 1024x500.
- Gaps before submission (not fixed here, image work): only 6
  screenshots per locale — Play needs 8 per language, Apple 10 per
  locale/size, plus Apple header/search assets. Regenerate from the
  final build screens and review visually before upload.

## Gate
Metadata/docs only. Nothing is published to either store before
Muhammad's APK test of 1.2.0+4 and his explicit upload order.
AppConfig.storeTitle was aligned to the new Play title so a future
upload cannot resurrect the generic one.
