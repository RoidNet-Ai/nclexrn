/// Original practice questions (EN, AR); banks are index-aligned.
/// Facts checked on 2026-11-30 against official pages:
/// https://www.ncsbn.org/public-files/2026_rn_test-plan.pdf
/// https://www.cdc.gov/infection-control/hcp/basics/transmission-based-precautions.html
/// https://www.cdc.gov/c-diff/hcp/clinical-overview/
/// https://www.nhlbi.nih.gov/health/heart/heart-beats
/// https://medlineplus.gov/ency/article/007198.htm
/// https://medlineplus.gov/lab-tests/pulse-oximetry/
/// https://medlineplus.gov/ency/article/001982.htm
/// https://www.ncbi.nlm.nih.gov/sites/books/NBK507915/
/// https://www.ncbi.nlm.nih.gov/books/NBK538247/
/// https://pmc.ncbi.nlm.nih.gov/articles/PMC4653986/
/// https://www.ncbi.nlm.nih.gov/books/NBK441917/
/// https://www.ncbi.nlm.nih.gov/books/NBK560654/
/// https://cdc.gov/diabetes/treatment/treatment-low-blood-sugar-hypoglycemia.html
/// https://www.cdc.gov/stroke/signs-symptoms/
/// https://psnet.ahrq.gov/web-mm/forgotten-turn
/// https://www.ncbi.nlm.nih.gov/sites/books/NBK470284/
library;

import 'models.dart';

export 'models.dart';

const kLocales = ['en', 'ar'];
const localeNames = {'en': 'English', 'ar': 'العربية'};
const topicKeys = ['sf', 'ba', 'ph', 'pa', 'ex'];

List<Q> bankFor(String locale) => switch (locale) {
      'ar' => bankAr,
      _ => bankEn,
    };

const bankEn = <Q>[
  Q('sf', 'A client is admitted with suspected measles. Which room placement is correct?',
      ['A private room with the door kept open', 'A shared room with another client who has measles', 'A single-patient airborne infection isolation room', 'Any room, if the client wears a mask'],
      2,
      [
        'An open door defeats the purpose of airborne isolation.', 
        'Sharing is not the standard for airborne placement here.', 
        'Correct. Measles needs Airborne Precautions in an airborne infection isolation room (AIIR).', 
        'A mask alone does not replace an AIIR when one is available.']),
  Q('sf', 'Which respiratory protection should the nurse wear when entering the room of a client with active pulmonary tuberculosis?',
      ['Safety goggles only', 'A standard surgical mask', 'A cloth face covering', 'A fit-tested N95 respirator'],
      3,
      [
        'Goggles protect the eyes but not the airway.', 
        'A surgical mask does not filter airborne particles well enough.', 
        'A cloth covering is not respiratory protection for tuberculosis.', 
        'Correct. Airborne Precautions call for a fit-tested N95 or higher-level respirator.']),
  Q('sf', 'A client has diarrhea from Clostridioides difficile infection. What hand hygiene step is most appropriate after care?',
      ['Use alcohol-based hand rub only', 'Wash hands with soap and water', 'Rinse with water alone', 'Put on a new pair of gloves only'],
      1,
      [
        'Alcohol rub does not kill C. diff spores.', 
        'Correct. Hand sanitizer does not kill C. diff spores, so washing with soap and water is preferred.', 
        'Water alone does not remove spores from the hands.', 
        'Gloves do not replace washing after glove removal.']),
  Q('sf', 'Which precaution category applies to a client with seasonal influenza?',
      ['Droplet Precautions with a surgical mask', 'Airborne Precautions with an N95 only', 'Contact Precautions only', 'No special precautions'],
      0,
      [
        'Correct. Influenza spreads mainly by respiratory droplets, so Droplet Precautions apply.', 
        'Airborne Precautions are not the usual category for seasonal flu.', 
        'Contact alone does not cover droplet spread.', 
        'Standard practice adds droplet precautions for influenza.']),
  Q('ba', 'What is the normal resting heart rate range for a healthy adult?',
      ['120 to 160 beats per minute', '40 to 60 beats per minute', '100 to 120 beats per minute', '60 to 100 beats per minute'],
      3,
      [
        '120 to 160 is well above normal at rest.', 
        '40 to 60 is below the normal resting range.', 
        '100 to 120 is above the normal resting range.', 
        'Correct. At rest, 60 to 100 beats per minute is normal for adults.']),
  Q('ba', 'What is the normal respiratory rate for an adult at rest?',
      ['6 to 10 breaths per minute', '12 to 20 breaths per minute', '22 to 30 breaths per minute', '30 to 40 breaths per minute'],
      1,
      [
        '6 to 10 is bradypnea in an adult.', 
        'Correct. A normal adult resting rate is 12 to 20 breaths per minute.', 
        '22 to 30 is tachypnea in an adult.', 
        '30 to 40 is a markedly fast adult rate.']),
  Q('ba', 'A client with no lung disease has a pulse oximeter reading. Which value is within the usual normal range?',
      ['90%', '88%', '97%', '92%'],
      2,
      [
        '90% is below the usual normal range.', 
        '88% is low and needs prompt assessment.', 
        'Correct. A normal oxygen saturation is generally between 95% and 100%.', 
        '92% is below the usual normal range.']),
  Q('ba', 'A client has a temperature of 101.2 F (38.4 C). Which statement describes this reading?',
      ['It is above 100.4 F (38 C), which usually indicates fever', 'It is within the normal range for adults', 'It is a low-grade reading below fever', 'It is hypothermia'],
      0,
      [
        'Correct. A temperature over 100.4 F (38 C) most often means fever.', 
        'Normal is about 98.6 F (37 C), so this is above normal.', 
        'Fever starts above 100.4 F, and this exceeds that.', 
        'Hypothermia means a low body temperature, not a high one.']),
  Q('ba', 'What is the possible score range of the Glasgow Coma Scale?',
      ['0 to 10', '3 to 15', '1 to 20', '5 to 25'],
      1,
      [
        'The scale does not start at 0 and does not end at 10.', 
        'Correct. The scale combines eye, verbal and motor responses, giving 3 to 15.', 
        'The scale does not run from 1 to 20.', 
        'The lowest possible score is 3, not 5.']),
  Q('ph', 'Which antidote does the nurse expect to be ordered for a client with heparin toxicity and serious bleeding?',
      ['Protamine sulfate', 'Vitamin K', 'Naloxone', 'Flumazenil'],
      0,
      [
        'Correct. Protamine binds heparin and neutralizes its anticoagulant effect.', 
        'Vitamin K is the antidote for warfarin.', 
        'Naloxone reverses opioids, not heparin.', 
        'Flumazenil reverses benzodiazepines, not heparin.']),
  Q('ph', 'A client taking warfarin has an INR far above the target and active bleeding. Which agent reverses warfarin?',
      ['Acetylcysteine', 'Protamine sulfate', 'Vitamin K', 'Naloxone'],
      2,
      [
        'Acetylcysteine is the antidote for acetaminophen.', 
        'Protamine sulfate is used for heparin.', 
        'Correct. Vitamin K reverses the effect of warfarin when bleeding or a very high INR occurs.', 
        'Naloxone reverses opioids.']),
  Q('ph', 'For most indications, what INR range is the usual target for a client on warfarin?',
      ['6.0 to 8.0', '0.8 to 1.2', '4.0 to 5.0', '2.0 to 3.0'],
      3,
      [
        '6.0 to 8.0 is dangerously high.', 
        '0.8 to 1.2 is typical of someone not taking warfarin.', 
        '4.0 to 5.0 is above the usual target.', 
        'Correct. An INR of 2 to 3 is the target for most indications.']),
  Q('ph', 'A client has slow, shallow respirations after an opioid overdose. Which medication does the nurse prepare?',
      ['Vitamin K', 'Protamine sulfate', 'Naloxone', 'Acetylcysteine'],
      2,
      [
        'Vitamin K is for warfarin.', 
        'Protamine sulfate is for heparin.', 
        'Correct. Naloxone reverses opioid-induced respiratory depression.', 
        'Acetylcysteine is for acetaminophen overdose.']),
  Q('ph', 'Which antidote treats acetaminophen overdose?',
      ['Naloxone', 'Acetylcysteine', 'Protamine sulfate', 'Vitamin K'],
      1,
      [
        'Naloxone is for opioids.', 
        'Correct. Acetylcysteine is the antidote for acetaminophen toxicity.', 
        'Protamine sulfate is for heparin.', 
        'Vitamin K is for warfarin.']),
  Q('ph', 'Which list names the five rights of medication administration?',
      ['Patient, drug, dose, route, time', 'Patient, drug, dose, nurse, unit', 'Drug, dose, price, route, time', 'Patient, doctor, dose, route, chart'],
      0,
      [
        'Correct. The five rights are right patient, drug, dose, route and time.', 
        'Nurse and unit are not among the five rights.', 
        'Price is not one of the five rights.', 
        'Doctor and chart are not among the five rights.']),
  Q('pa', 'A conscious client with diabetes has a blood glucose of 62 mg/dL. What is the best first action?',
      ['Have the client rest and recheck in an hour', 'Give a large meal and recheck tomorrow', 'Give a long-acting insulin dose', 'Give 15 grams of fast-acting carbohydrate and recheck in 15 minutes'],
      3,
      [
        'Waiting an hour risks worsening hypoglycemia.', 
        'A large delayed meal leaves low glucose untreated.', 
        'Insulin would lower glucose further.', 
        'Correct. This is the 15-15 rule: 15 g of carbohydrate, then recheck after 15 minutes.']),
  Q('pa', 'A client develops hives, wheezing and hypotension after an injection. Which medication is first-line?',
      ['Epinephrine given intramuscularly', 'Oral diphenhydramine alone', 'An oral corticosteroid alone', 'Albuterol alone'],
      0,
      [
        'Correct. Intramuscular epinephrine into the anterolateral thigh is first-line for anaphylaxis.', 
        'Antihistamines alone do not treat airway and circulation effects.', 
        'Corticosteroids alone act too slowly in anaphylaxis.', 
        'Albuterol alone does not treat shock or swelling.']),
  Q('pa', 'What does the F.A.S.T. stroke screen stand for?',
      ['Fatigue, Appetite loss, Swelling, Thirst', 'Fever, Anxiety, Sweating, Tremor', 'Face drooping, Arm weakness, Speech difficulty, Time to call 911', 'Fall, Ache, Seizure, Tingling'],
      2,
      [
        'Those words do not match the stroke screen.', 
        'Those are not the F.A.S.T. components.', 
        'Correct. F.A.S.T. is Face, Arm, Speech, Time to call 9-1-1.', 
        'Those words do not match the stroke screen either.']),
  Q('ba', 'For a bedbound client at risk for pressure injury, what is the minimum repositioning interval commonly advised?',
      ['Once a day', 'Once per shift', 'Every 8 hours', 'At least every 2 hours'],
      3,
      [
        'Once a day is far too infrequent.', 
        'Once per shift is too infrequent.', 
        'Every 8 hours is too infrequent.', 
        'Correct. Guidelines suggest repositioning at-risk clients at least every 2 hours.']),
  Q('ph', 'A potassium result is 6.4 mEq/L. Which finding should the nurse expect to monitor on the ECG?',
      ['Normal sinus tracing only', 'Peaked T waves and arrhythmias', 'Absent P waves from low potassium', 'A prolonged U wave only'],
      1,
      [
        '6.4 is high, so a normal tracing cannot be assumed.', 
        'Correct. Severe hyperkalemia can cause cardiac arrhythmias, so continuous ECG monitoring matters.', 
        'Hypokalemia, not high potassium, is linked to U waves.', 
        'The risk is arrhythmia in general, not one benign sign.']),
  Q('ex', 'What is the minimum number of items an NCLEX-RN candidate must answer?',
      ['150', '50', '100', '85'],
      3,
      [
        '150 is the maximum, not the minimum.', 
        '50 is below the minimum.', 
        '100 is not the minimum.', 
        'Correct. RN candidates answer between 85 and 150 items within five hours.']),
  Q('ex', 'How long is the time limit for the NCLEX-RN, including optional breaks?',
      ['Two hours', 'Five hours', 'Three hours', 'Eight hours'],
      1,
      [
        'Two hours is too short.', 
        'Correct. The five-hour limit includes the introduction and all breaks.', 
        'Three hours is too short.', 
        'Eight hours is too long.']),
  Q('ex', 'In the minimum-length NCLEX-RN, how many items form the clinical judgment case studies?',
      ['30 items in 5 case studies', '6 items in 1 case study', '18 items in 3 case studies', '52 items in 8 case studies'],
      2,
      [
        'The minimum exam does not have five case studies.', 
        'One case study is not the whole clinical judgment set.', 
        'Correct. Three case studies of six items each give 18 items.', 
        '52 is the number of regular content items.']),
  Q('ex', 'How many steps does the NCSBN Clinical Judgment Measurement Model measure in each case study?',
      ['Six', 'Three', 'Four', 'Eight'],
      0,
      [
        'Correct. Each case study measures six steps from recognizing cues to evaluating outcomes.', 
        'Three steps would omit half of the model.', 
        'Four steps would omit part of the model.', 
        'The model has six steps, not eight.']),
  Q('ex', 'Which Client Needs category carries the largest single percentage range in the NCLEX-RN test plan?',
      ['Basic Care and Comfort, 6 to 12 percent', 'Psychosocial Integrity, 6 to 12 percent', 'Health Promotion and Maintenance, 6 to 12 percent', 'Management of Care, 15 to 21 percent'],
      3,
      [
        'Basic Care and Comfort is listed at 6 to 12 percent.', 
        'Psychosocial Integrity is listed at 6 to 12 percent.', 
        'Health Promotion is listed at 6 to 12 percent.', 
        'Correct. Management of Care is listed at 15 to 21 percent in the 2026 plan.']),
  Q('ex', 'Which Client Needs category has a listed range of 13 to 19 percent?',
      ['Management of Care', 'Pharmacological and Parenteral Therapies', 'Reduction of Risk Potential', 'Basic Care and Comfort'],
      1,
      [
        'Management of Care is 15 to 21 percent.', 
        'Correct. Pharmacological and Parenteral Therapies is 13 to 19 percent.', 
        'Reduction of Risk Potential is 9 to 15 percent.', 
        'Basic Care and Comfort is 6 to 12 percent.']),
  Q('ex', 'When does an NCLEX-RN candidate pass, according to the test plan?',
      ['When performance is at or above the passing standard', 'When 75 percent of items are correct', 'When exactly 85 items are answered', 'When the exam ends before 150 items'],
      0,
      [
        'Correct. There is no fixed percentage of correct answers, and length does not show pass or fail.', 
        'The plan states there is no fixed percentage correct.', 
        'Answering 85 items is the minimum, not a pass rule.', 
        'Exam length does not indicate a pass or fail result.']),
];

const bankAr = <Q>[
  Q('sf', 'أُدخل مريض يُشتبه بإصابته بالحصبة. أي وضع للغرفة صحيح؟',
      ['غرفة خاصة وبابها مفتوح دائماً', 'غرفة مشتركة مع مريض آخر مصاب بالحصبة', 'غرفة عزل فردية للعدوى المحمولة جواً', 'أي غرفة إذا ارتدى المريض كمامة'],
      2,
      [
        'الباب المفتوح يُبطل غرض العزل الجوي.', 
        'المشاركة ليست المعيار في العزل الجوي هنا.', 
        'صحيح. تتطلب الحصبة احتياطات العدوى المحمولة جواً في غرفة عزل مخصصة.', 
        'الكمامة وحدها لا تغني عن غرفة العزل عند توفرها.']),
  Q('sf', 'أي وسيلة حماية تنفسية ترتديها الممرضة عند دخول غرفة مريض بسل رئوي نشط؟',
      ['نظارات واقية فقط', 'كمامة جراحية عادية', 'غطاء وجه قماشي', 'قناع تنفسي N95 تم اختبار ملاءمته'],
      3,
      [
        'النظارات تحمي العين لا المجرى التنفسي.', 
        'الكمامة الجراحية لا ترشح الجسيمات المحمولة جواً بما يكفي.', 
        'الغطاء القماشي ليس حماية تنفسية من السل.', 
        'صحيح. تتطلب الاحتياطات الجوية قناع N95 أو أعلى بعد اختبار الملاءمة.']),
  Q('sf', 'لدى مريض إسهال بسبب عدوى المطثية العسيرة. ما أنسب خطوة لنظافة اليدين بعد الرعاية؟',
      ['استخدام معقم كحولي للأيدي فقط', 'غسل اليدين بالماء والصابون', 'الشطف بالماء وحده', 'ارتداء قفازات جديدة فقط'],
      1,
      [
        'المعقم الكحولي لا يقتل أبواغ المطثية العسيرة.', 
        'صحيح. المعقم لا يقتل أبواغ المطثية العسيرة لذا يفضل الماء والصابون.', 
        'الماء وحده لا يزيل الأبواغ عن اليدين.', 
        'القفازات لا تغني عن الغسل بعد خلعها.']),
  Q('sf', 'أي فئة احتياطات تنطبق على مريض بالإنفلونزا الموسمية؟',
      ['احتياطات الرذاذ مع كمامة جراحية', 'احتياطات جوية مع N95 فقط', 'احتياطات التلامس فقط', 'لا حاجة لاحتياطات خاصة'],
      0,
      [
        'صحيح. تنتقل الإنفلونزا غالباً عبر الرذاذ التنفسي فتنطبق احتياطات الرذاذ.', 
        'الاحتياطات الجوية ليست الفئة المعتادة للإنفلونزا الموسمية.', 
        'التلامس وحده لا يغطي انتقال الرذاذ.', 
        'الممارسة المعتادة تضيف احتياطات الرذاذ للإنفلونزا.']),
  Q('ba', 'ما المعدل الطبيعي لنبض القلب في الراحة لدى البالغ السليم؟',
      ['من 120 إلى 160 نبضة في الدقيقة', 'من 40 إلى 60 نبضة في الدقيقة', 'من 100 إلى 120 نبضة في الدقيقة', 'من 60 إلى 100 نبضة في الدقيقة'],
      3,
      [
        'من 120 إلى 160 أعلى بكثير من الطبيعي في الراحة.', 
        'من 40 إلى 60 أقل من المعدل الطبيعي.', 
        'من 100 إلى 120 أعلى من المعدل الطبيعي.', 
        'صحيح. المعدل الطبيعي في الراحة للبالغين من 60 إلى 100 نبضة في الدقيقة.']),
  Q('ba', 'ما معدل التنفس الطبيعي لدى البالغ في الراحة؟',
      ['من 6 إلى 10 أنفاس في الدقيقة', 'من 12 إلى 20 نفساً في الدقيقة', 'من 22 إلى 30 نفساً في الدقيقة', 'من 30 إلى 40 نفساً في الدقيقة'],
      1,
      [
        'من 6 إلى 10 بطء تنفس عند البالغ.', 
        'صحيح. المعدل الطبيعي للبالغ في الراحة من 12 إلى 20 نفساً في الدقيقة.', 
        'من 22 إلى 30 تسرع تنفس عند البالغ.', 
        'من 30 إلى 40 معدل سريع جداً للبالغ.']),
  Q('ba', 'قراءة مقياس الأكسجة لمريض بلا مرض رئوي. أي قيمة ضمن المعدل الطبيعي المعتاد؟',
      ['90%', '88%', '97%', '92%'],
      2,
      [
        '90% أقل من المعدل الطبيعي المعتاد.', 
        '88% منخفضة وتستدعي تقييماً سريعاً.', 
        'صحيح. تشبع الأكسجين الطبيعي يتراوح عادة بين 95% و100%.', 
        '92% أقل من المعدل الطبيعي المعتاد.']),
  Q('ba', 'درجة حرارة مريض 38.4 مئوية (101.2 فهرنهايت). أي عبارة تصف القراءة؟',
      ['فوق 38 مئوية (100.4 فهرنهايت) وتدل عادة على حمى', 'ضمن المعدل الطبيعي للبالغين', 'قراءة منخفضة دون الحمى', 'انخفاض حرارة الجسم'],
      0,
      [
        'صحيح. درجة الحرارة فوق 38 مئوية تعني في الغالب حمى.', 
        'الطبيعي نحو 37 مئوية لذا القراءة أعلى منه.', 
        'تبدأ الحمى فوق 38 مئوية وهذه القراءة تتجاوزها.', 
        'انخفاض الحرارة يعني حرارة منخفضة لا مرتفعة.']),
  Q('ba', 'ما نطاق الدرجات الممكنة لمقياس غلاسكو للغيبوبة؟',
      ['من 0 إلى 10', 'من 3 إلى 15', 'من 1 إلى 20', 'من 5 إلى 25'],
      1,
      [
        'المقياس لا يبدأ بصفر ولا ينتهي عند 10.', 
        'صحيح. يجمع المقياس استجابات العين والكلام والحركة فتتراوح الدرجة من 3 إلى 15.', 
        'المقياس لا يمتد من 1 إلى 20.', 
        'أدنى درجة ممكنة 3 لا 5.']),
  Q('ph', 'أي ترياق تتوقع الممرضة طلبه لمريض لديه سمّية هيبارين ونزف خطير؟',
      ['سلفات البروتامين', 'فيتامين ك', 'النالوكسون', 'الفلومازينيل'],
      0,
      [
        'صحيح. يرتبط البروتامين بالهيبارين ويبطل مفعوله المضاد للتخثر.', 
        'فيتامين ك ترياق الوارفارين.', 
        'النالوكسون يعكس مفعول الأفيونات لا الهيبارين.', 
        'الفلومازينيل يعكس البنزوديازيبينات لا الهيبارين.']),
  Q('ph', 'مريض يتناول الوارفارين لديه INR أعلى بكثير من المستهدف ونزف نشط. ما العامل الذي يعكس الوارفارين؟',
      ['الأسيتيل سيستئين', 'سلفات البروتامين', 'فيتامين ك', 'النالوكسون'],
      2,
      [
        'الأسيتيل سيستئين ترياق الباراسيتامول.', 
        'البروتامين يُستخدم مع الهيبارين.', 
        'صحيح. يعكس فيتامين ك مفعول الوارفارين عند النزف أو ارتفاع INR الشديد.', 
        'النالوكسون يعكس الأفيونات.']),
  Q('ph', 'ما نطاق INR المستهدف المعتاد في معظم الحالات لمريض يتناول الوارفارين؟',
      ['من 6.0 إلى 8.0', 'من 0.8 إلى 1.2', 'من 4.0 إلى 5.0', 'من 2.0 إلى 3.0'],
      3,
      [
        'من 6.0 إلى 8.0 مرتفع بشكل خطير.', 
        'من 0.8 إلى 1.2 يشبه من لا يتناول الوارفارين.', 
        'من 4.0 إلى 5.0 أعلى من المستهدف المعتاد.', 
        'صحيح. نطاق INR من 2 إلى 3 هو المستهدف في معظم الاستطباب.']),
  Q('ph', 'تنفس مريض بطيء وسطحي بعد جرعة زائدة من الأفيونات. أي دواء تجهزه الممرضة؟',
      ['فيتامين ك', 'سلفات البروتامين', 'النالوكسون', 'الأسيتيل سيستئين'],
      2,
      [
        'فيتامين ك للوارفارين.', 
        'البروتامين للهيبارين.', 
        'صحيح. يعكس النالوكسون تثبيط التنفس الناتج عن الأفيونات.', 
        'الأسيتيل سيستئين لجرعة الباراسيتامول الزائدة.']),
  Q('ph', 'أي ترياق يعالج الجرعة الزائدة من الباراسيتامول؟',
      ['النالوكسون', 'الأسيتيل سيستئين', 'سلفات البروتامين', 'فيتامين ك'],
      1,
      [
        'النالوكسون للأفيونات.', 
        'صحيح. الأسيتيل سيستئين هو ترياق سمّية الباراسيتامول.', 
        'البروتامين للهيبارين.', 
        'فيتامين ك للوارفارين.']),
  Q('ph', 'أي قائمة تسمّي الحقوق الخمسة لإعطاء الدواء؟',
      ['المريض والدواء والجرعة والطريق والوقت', 'المريض والدواء والجرعة والممرض والقسم', 'الدواء والجرعة والسعر والطريق والوقت', 'المريض والطبيب والجرعة والطريق والسجل'],
      0,
      [
        'صحيح. الحقوق الخمسة: المريض الصحيح والدواء والجرعة والطريق والوقت.', 
        'الممرض والقسم ليسا من الحقوق الخمسة.', 
        'السعر ليس من الحقوق الخمسة.', 
        'الطبيب والسجل ليسا من الحقوق الخمسة.']),
  Q('pa', 'مريض سكري واعٍ مستوى سكره 62 ملغ/دل. ما أفضل إجراء أول؟',
      ['أن يرتاح المريض ويُعاد الفحص بعد ساعة', 'إعطاء وجبة كبيرة وإعادة الفحص غداً', 'إعطاء جرعة إنسولين طويل المفعول', 'إعطاء 15 غراماً من كربوهيدرات سريعة المفعول وإعادة الفحص بعد 15 دقيقة'],
      3,
      [
        'الانتظار ساعة قد يفاقم نقص السكر.', 
        'وجبة كبيرة متأخرة تترك السكر المنخفض دون علاج.', 
        'الإنسولين سيخفض السكر أكثر.', 
        'صحيح. هذه قاعدة 15-15: 15 غراماً من الكربوهيدرات ثم إعادة الفحص بعد 15 دقيقة.']),
  Q('pa', 'ظهرت على مريض شرى وصفير وهبوط ضغط بعد حقنة. أي دواء هو الخط الأول؟',
      ['الإبينفرين بالحقن العضلي', 'ديفينهيدرامين فموي وحده', 'كورتيكوستيرويد فموي وحده', 'ألبوتيرول وحده'],
      0,
      [
        'صحيح. الإبينفرين العضلي في الفخذ الجانبي الأمامي هو الخط الأول للحساسية المفرطة.', 
        'مضادات الهيستامين وحدها لا تعالج تأثير المجرى الهوائي والدورة.', 
        'الكورتيكوستيرويد وحده بطيء المفعول في الحساسية المفرطة.', 
        'الألبوتيرول وحده لا يعالج الصدمة أو التورم.']),
  Q('pa', 'ماذا يعني اختصار F.A.S.T. لفحص السكتة الدماغية؟',
      ['تعب وفقدان شهية وتورم وعطش', 'حمى وقلق وتعرق ورجفة', 'تدلّي الوجه وضعف الذراع وصعوبة الكلام والوقت للاتصال بالطوارئ', 'سقوط وألم ونوبة وتنميل'],
      2,
      [
        'هذه الكلمات لا تطابق فحص السكتة.', 
        'هذه ليست مكونات F.A.S.T.', 
        'صحيح. F.A.S.T. هي الوجه والذراع والكلام والوقت للاتصال بالطوارئ.', 
        'هذه الكلمات لا تطابق فحص السكتة أيضاً.']),
  Q('ba', 'لمريض طريح الفراش معرّض لقرح الضغط، ما أقل فاصل لتغيير الوضعية يُنصح به عادة؟',
      ['مرة في اليوم', 'مرة في كل مناوبة', 'مرة كل 8 ساعات', 'مرة كل ساعتين على الأقل'],
      3,
      [
        'مرة يومياً قليلة جداً.', 
        'مرة في كل مناوبة قليلة جداً.', 
        'كل 8 ساعات فاصل طويل.', 
        'صحيح. تنصح الإرشادات بتغيير وضعية المعرّضين مرة كل ساعتين على الأقل.']),
  Q('ph', 'نتيجة البوتاسيوم 6.4 ملي مكافئ/لتر. ما الذي تراقبه الممرضة في تخطيط القلب؟',
      ['تخطيط جيبي طبيعي فقط', 'موجات T المدببة واضطرابات النظم', 'غياب موجات P بسبب نقص البوتاسيوم', 'موجة U ممتدة فقط'],
      1,
      [
        '6.4 مرتفع فلا يُفترض تخطيط طبيعي.', 
        'صحيح. فرط البوتاسيوم الشديد قد يسبب اضطرابات نظم لذا تهم المراقبة المستمرة.', 
        'موجة U ترتبط بنقص البوتاسيوم لا بارتفاعه.', 
        'الخطر اضطراب النظم عموماً لا علامة حميدة واحدة.']),
  Q('ex', 'ما الحد الأدنى لعدد أسئلة NCLEX-RN التي يجب أن يجيب عنها المرشح؟',
      ['150', '50', '100', '85'],
      3,
      [
        '150 هو الحد الأقصى لا الأدنى.', 
        '50 أقل من الحد الأدنى.', 
        '100 ليس الحد الأدنى.', 
        'صحيح. يجيب مرشحو RN عن 85 إلى 150 سؤالاً خلال خمس ساعات.']),
  Q('ex', 'ما المدة الزمنية الكلية لـ NCLEX-RN شاملةً الاستراحات الاختيارية؟',
      ['ساعتان', 'خمس ساعات', 'ثلاث ساعات', 'ثماني ساعات'],
      1,
      [
        'ساعتان قصيرة جداً.', 
        'صحيح. تشمل الساعات الخمس الشاشة التمهيدية وكل الاستراحات.', 
        'ثلاث ساعات قصيرة جداً.', 
        'ثماني ساعات طويلة جداً.']),
  Q('ex', 'في الحد الأدنى لطول NCLEX-RN، كم عنصراً تشكّل دراسات حالة الحكم السريري؟',
      ['30 عنصراً في 5 دراسات حالة', '6 عناصر في دراسة حالة واحدة', '18 عنصراً في 3 دراسات حالة', '52 عنصراً في 8 دراسات حالة'],
      2,
      [
        'الحد الأدنى لا يضم خمس دراسات حالة.', 
        'دراسة حالة واحدة ليست مجموعة الحكم السريري كاملة.', 
        'صحيح. ثلاث دراسات حالة من ستة عناصر تعطي 18 عنصراً.', 
        '52 هو عدد عناصر المحتوى العادية.']),
  Q('ex', 'كم خطوة يقيسها نموذج NCSBN لقياس الحكم السريري في كل دراسة حالة؟',
      ['ست', 'ثلاث', 'أربع', 'ثماني'],
      0,
      [
        'صحيح. تقيس كل دراسة حالة ست خطوات من التقاط المؤشرات إلى تقييم النتائج.', 
        'ثلاث خطوات تُسقط نصف النموذج.', 
        'أربع خطوات تُسقط جزءاً من النموذج.', 
        'للنموذج ست خطوات لا ثماني.']),
  Q('ex', 'أي فئة من احتياجات العميل لها أكبر نطاق نسبي في خطة اختبار NCLEX-RN؟',
      ['الرعاية الأساسية والراحة، من 6 إلى 12 بالمئة', 'السلامة النفسية الاجتماعية، من 6 إلى 12 بالمئة', 'تعزيز الصحة والحفاظ عليها، من 6 إلى 12 بالمئة', 'إدارة الرعاية، من 15 إلى 21 بالمئة'],
      3,
      [
        'الرعاية الأساسية والراحة من 6 إلى 12 بالمئة.', 
        'السلامة النفسية الاجتماعية من 6 إلى 12 بالمئة.', 
        'تعزيز الصحة من 6 إلى 12 بالمئة.', 
        'صحيح. إدارة الرعاية بنسبة 15 إلى 21 بالمئة في خطة 2026.']),
  Q('ex', 'أي فئة من احتياجات العميل نسبتها المدرجة من 13 إلى 19 بالمئة؟',
      ['إدارة الرعاية', 'العلاجات الدوائية والوريدية', 'تقليل احتمال الخطر', 'الرعاية الأساسية والراحة'],
      1,
      [
        'إدارة الرعاية من 15 إلى 21 بالمئة.', 
        'صحيح. العلاجات الدوائية والوريدية من 13 إلى 19 بالمئة.', 
        'تقليل احتمال الخطر من 9 إلى 15 بالمئة.', 
        'الرعاية الأساسية والراحة من 6 إلى 12 بالمئة.']),
  Q('ex', 'متى ينجح مرشح NCLEX-RN وفق خطة الاختبار؟',
      ['عندما يكون أداؤه عند معيار النجاح أو أعلى منه', 'عندما تكون 75 بالمئة من الإجابات صحيحة', 'عندما يجيب عن 85 سؤالاً بالضبط', 'عندما ينتهي الاختبار قبل 150 سؤالاً'],
      0,
      [
        'صحيح. لا توجد نسبة ثابتة للإجابات الصحيحة وطول الاختبار لا يدل على النجاح أو الرسوب.', 
        'الخطة تنص على أنه لا توجد نسبة صحيحة ثابتة.', 
        '85 سؤالاً هو الحد الأدنى لا قاعدة النجاح.', 
        'طول الاختبار لا يدل على نجاح أو رسوب.']),
];


/// One-line teaching point per bank question, index-aligned with [bankEn].
/// Facts from the same official sources cited at the top of this file.
const teachEn = <String>[
  'Airborne infections like measles need an airborne infection isolation room (AIIR).',
  'Airborne Precautions call for a fit-tested N95 or higher respirator.',
  'Alcohol rub does not kill C. diff spores - wash with soap and water.',
  'Seasonal influenza: Droplet Precautions and a surgical mask.',
  'Normal adult resting pulse: 60 to 100 beats per minute.',
  'Normal adult breathing at rest: 12 to 20 breaths per minute.',
  'Normal SpO2 is 95 to 100 percent; low 90s and below is abnormal.',
  'In adults, fever usually starts above 100.4 F (38 C).',
  'The Glasgow Coma Scale runs 3 to 15; 15 is fully alert.',
  'Antidote pair to memorize: heparin - protamine sulfate.',
  'Antidote pair to memorize: warfarin - vitamin K.',
  'Usual warfarin target: INR 2.0 to 3.0 for most indications.',
  'Opioid overdose with slow breathing: give naloxone.',
  'Acetaminophen overdose: give acetylcysteine.',
  'Five rights: right patient, drug, dose, route, time.',
  'Conscious with low glucose: 15 g fast carbohydrate, recheck in 15 minutes.',
  'Anaphylaxis first-line: intramuscular epinephrine in the outer thigh.',
  'Stroke screen F.A.S.T.: Face, Arm, Speech, Time to call 911.',
  'Reposition clients at risk for pressure injury at least every 2 hours.',
  'Hyperkalemia can trigger arrhythmias - watch the ECG for peaked T waves.',
  'NCLEX-RN length: 85 to 150 items within five hours.',
  'The five-hour NCLEX limit includes the tutorial and all breaks.',
  'Minimum-length exam: 3 case studies of 6 items, 18 clinical judgment items.',
  'The NCSBN Clinical Judgment Measurement Model has six steps.',
  'Management of Care is the largest test-plan slice: 15 to 21 percent.',
  'Pharmacological and Parenteral Therapies: 13 to 19 percent of the plan.',
  'No fixed percentage passes the NCLEX - the computer judges ability against the passing standard.',
];

/// Arabic teaching points, index-aligned with [bankAr].
const teachAr = <String>[
  'العدوى المحمولة جواً مثل الحصبة تحتاج غرفة عزل خاصة بالعدوى الجوية.',
  'احتياطات العدوى الجوية تتطلب كمامة N95 مُختبرة الملاءمة أو أعلى.',
  'المعقم الكحولي لا يقتل أبواغ المطثية العسيرة - اغسل يديك بالماء والصابون.',
  'الإنفلونزا الموسمية: احتياطات الرذاذ مع كمامة جراحية.',
  'نبض البالغ الطبيعي في الراحة: 60 إلى 100 نبضة في الدقيقة.',
  'تنفس البالغ الطبيعي في الراحة: 12 إلى 20 نفساً في الدقيقة.',
  'تشبع الأكسجين الطبيعي 95 إلى 100 بالمئة؛ ما دون ذلك غير طبيعي.',
  'عند البالغين، تبدأ الحمى عادة فوق 38 درجة مئوية (100.4 فهرنهايت).',
  'مقياس غلاسكو للغيبوبة يتراوح من 3 إلى 15؛ و15 يعني يقظة كاملة.',
  'زوج ترياق للحفظ: الهيبارين - بروتامين سلفات.',
  'زوج ترياق للحفظ: الوارفارين - فيتامين K.',
  'هدف الوارفارين المعتاد: INR من 2.0 إلى 3.0 لمعظم الاستخدامات.',
  'جرعة زائدة من الأفيون مع تنفس بطيء: أعطِ النالوكسون.',
  'جرعة زائدة من الباراسيتامول: أعطِ الأسيتيل سيستئين.',
  'الحقوق الخمسة: المريض والدواء والجرعة والطريق والوقت الصحيحة.',
  'واعٍ مع سكر منخفض: 15 غرام كربوهيدرات سريعة ثم أعد القياس بعد 15 دقيقة.',
  'الخط الأول للتأق: إبينفرين عضلي في الفخذ الأمامي الجانبي.',
  'فحص السكتة F.A.S.T.: الوجه، الذراع، الكلام، الوقت للاتصال بالطوارئ.',
  'أعد تقليب المرضى المعرضين لقرح الضغط كل ساعتين على الأقل.',
  'فرط بوتاسيوم الدم قد يسبب اضطراب نظم - راقب موجات T المدببة في تخطيط القلب.',
  'عدد أسئلة NCLEX-RN: من 85 إلى 150 سؤالاً خلال خمس ساعات.',
  'حد الخمس ساعات يشمل المقدمة وكل الاستراحات.',
  'الاختبار الأدنى: 3 دراسات حالة × 6 أسئلة = 18 سؤال حكم سريري.',
  'نموذج قياس الحكم السريري من NCSBN يتكون من ست خطوات.',
  'إدارة الرعاية هي أكبر حصة في خطة الاختبار: 15 إلى 21 بالمئة.',
  'العلاجات الدوائية والحقنية: 13 إلى 19 بالمئة من الخطة.',
  'لا توجد نسبة ثابتة للنجاح - الحاسوب يقدّر القدرة مقابل معيار النجاح.',
];

String teachOf(String locale, int index) =>
    (locale == 'ar' ? teachAr : teachEn)[index];

/// Next-Gen style multiple-response items (select all that apply), EN.
/// Original questions; facts from the same official sources cited above.
const bankMrEn = <Qmr>[
  Qmr('sf',
      'A client has diarrhea from Clostridioides difficile infection. Which actions are appropriate? Select all that apply.',
      [
        'Wash hands with soap and water after care',
        'Use alcohol-based hand rub as the only hand hygiene',
        'Wear gloves when caring for the client',
        'Wear a gown when clothing may touch the client or surfaces',
        'Share the blood pressure cuff with the next client without cleaning'
      ],
      [0, 2, 3],
      [
        'Correct. Soap and water physically removes C. diff spores.',
        'Alcohol rub does not kill C. diff spores.',
        'Correct. Gloves are part of Contact Precautions for C. diff.',
        'Correct. A gown protects clothing during care.',
        'Shared equipment must be cleaned before another client uses it.'
      ],
      'C. diff = Contact Precautions: soap-and-water hand hygiene, gloves, gown, dedicated or cleaned equipment.'),
  Qmr('sf',
      'Which infections call for Airborne Precautions with a fit-tested N95 respirator? Select all that apply.',
      [
        'Tuberculosis',
        'Measles',
        'Seasonal influenza',
        'Clostridioides difficile diarrhea',
        'Norovirus gastroenteritis'
      ],
      [0, 1],
      [
        'Correct. Tuberculosis is airborne - N95 or higher.',
        'Correct. Measles is airborne - AIIR and N95.',
        'Influenza is droplet - surgical mask, not airborne.',
        'C. diff spreads by contact, not air.',
        'Norovirus spreads by contact.'
      ],
      'Airborne: TB and measles. Droplet: influenza. Contact: C. diff and norovirus.'),
  Qmr('ba',
      'Which findings are within the usual normal range for a resting adult? Select all that apply.',
      [
        'Heart rate 76 beats per minute',
        'Respiratory rate 16 breaths per minute',
        'Oxygen saturation 98 percent',
        'Temperature 101.5 F (38.6 C)',
        'Oxygen saturation 89 percent'
      ],
      [0, 1, 2],
      [
        'Correct. 60 to 100 beats per minute is normal.',
        'Correct. 12 to 20 breaths per minute is normal.',
        'Correct. 95 to 100 percent is normal.',
        'Above 100.4 F (38 C) is fever.',
        '89 percent is low and needs prompt assessment.'
      ],
      'Normal vitals: pulse 60-100, respirations 12-20, SpO2 95-100%, fever above 100.4 F.'),
  Qmr('pa',
      'A conscious client has a blood glucose of 61 mg/dL. Which are fast carbohydrates that fit the 15-15 rule? Select all that apply.',
      [
        'Glucose tablets (per package dose)',
        '4 ounces (half a cup) of fruit juice',
        'Regular, not diet, soda',
        'Diet soda',
        'A handful of cheese cubes'
      ],
      [0, 1, 2],
      [
        'Correct. Glucose tablets are a measured fast carbohydrate.',
        'Correct. Juice is a standard 15 g option.',
        'Correct. Regular soda contains sugar; diet soda does not.',
        'Diet soda has no sugar to raise glucose.',
        'Cheese is fat and protein - too slow for hypoglycemia.'
      ],
      '15-15 rule: 15 g fast carbohydrate, wait 15 minutes, recheck.'),
  Qmr('pa', 'Which are warning signs of stroke? Select all that apply.',
      [
        'Sudden numbness of the face, arm or leg, especially on one side',
        'Sudden confusion or trouble speaking',
        'Sudden trouble seeing in one or both eyes',
        'Sudden severe headache with no known cause',
        'Gradual joint stiffness over several months'
      ],
      [0, 1, 2, 3],
      [
        'Correct. One-sided numbness is a classic sign.',
        'Correct. Trouble speaking is part of F.A.S.T.',
        'Correct. Sudden vision change is a stroke sign.',
        'Correct. Sudden severe headache can signal stroke.',
        'Gradual stiffness is not a stroke warning sign.'
      ],
      'Stroke signs come on suddenly: face, arm, speech, vision, walking, severe headache - call 911.'),
  Qmr('ph', 'Which antidote statements are correct? Select all that apply.',
      [
        'Vitamin K reverses warfarin',
        'Protamine sulfate reverses heparin',
        'Naloxone reverses opioid respiratory depression',
        'Acetylcysteine treats acetaminophen overdose',
        'Flumazenil reverses heparin'
      ],
      [0, 1, 2, 3],
      [
        'Correct pair: warfarin - vitamin K.',
        'Correct pair: heparin - protamine.',
        'Correct. Naloxone reverses opioids.',
        'Correct pair: acetaminophen - acetylcysteine.',
        'Flumazenil is for benzodiazepines, not heparin.'
      ],
      'Antidote pairs: warfarin-vitamin K, heparin-protamine, opioid-naloxone, acetaminophen-acetylcysteine.'),
  Qmr('ph',
      'Which belong to the five rights of medication administration? Select all that apply.',
      ['Right patient', 'Right drug', 'Right dose', 'Right route', 'Right price'],
      [0, 1, 2, 3],
      [
        'Right patient is one of the five rights.',
        'Right drug is one of the five rights.',
        'Right dose is one of the five rights.',
        'Right route is one; right time is the fifth.',
        'Price is not one of the five rights.'
      ],
      'Five rights: patient, drug, dose, route, time.'),
  Qmr('ph', 'A potassium result is 6.8 mEq/L. Which statements are correct? Select all that apply.',
      [
        'This value is abnormally high',
        'Peaked T waves can appear on the ECG',
        'Cardiac monitoring is appropriate',
        'A prominent U wave is the hallmark of high potassium',
        'High potassium has no effect on the heart'
      ],
      [0, 1, 2],
      [
        'Correct. 6.8 mEq/L is severe hyperkalemia territory.',
        'Correct. Peaked T waves are a classic sign.',
        'Correct. Severe hyperkalemia can cause arrhythmias - monitor.',
        'U waves point to low potassium, not high.',
        'Hyperkalemia is dangerous precisely because of cardiac effects.'
      ],
      'Hyperkalemia: peaked T waves, arrhythmia risk, cardiac monitoring.'),
  Qmr('ex', 'Which statements about the real NCLEX-RN are true? Select all that apply.',
      [
        'It is a computerized adaptive test',
        'Candidates answer between 85 and 150 items',
        'There is no fixed percentage of correct answers needed to pass',
        'Every candidate receives the same set of items',
        'It includes clinical judgment case studies'
      ],
      [0, 1, 2, 4],
      [
        'Correct. The exam adapts to the candidate.',
        'Correct. 85 minimum, 150 maximum.',
        'Correct. Passing is judged against the passing standard, not a percentage.',
        'Each candidate gets a different, adaptive set.',
        'Correct. Case studies measure clinical judgment.'
      ],
      'The NCLEX is adaptive: variable length, no percentage pass mark, case studies included.'),
  Qmr('pa',
      'A client develops hives, wheezing and hypotension after an injection. Which are appropriate first-line steps? Select all that apply.',
      [
        'Give epinephrine intramuscularly into the anterolateral thigh',
        'Start with oral diphenhydramine and observe overnight',
        'Call for emergency help',
        'Give an oral corticosteroid as the only treatment',
        'Document the reaction before treating it'
      ],
      [0, 2],
      [
        'Correct. IM epinephrine is first-line for anaphylaxis.',
        'Antihistamines alone do not treat airway or circulation collapse.',
        'Correct. Anaphylaxis is an emergency - activate help.',
        'Steroids act too slowly to be first-line.',
        'Document after treatment, never before.'
      ],
      'Anaphylaxis: IM epinephrine first, call for help - antihistamines and steroids are adjuncts only.'),
];

/// Arabic multiple-response items, index-aligned with [bankMrEn].
const bankMrAr = <Qmr>[
  Qmr('sf',
      'مريض مصاب بإسهال بسبب المطثية العسيرة. ما الإجراءات المناسبة؟ اختر كل ما ينطبق.',
      [
        'غسل اليدين بالماء والصابون بعد الرعاية',
        'استخدام المعقم الكحولي كوسيلة وحيدة لتعقيم اليدين',
        'لبس القفازات عند رعاية المريض',
        'لبس رداء عازل عند احتمال ملامسة الملابس للمريض أو الأسطح',
        'مشاركة جهاز قياس الضغط مع المريض التالي دون تنظيف'
      ],
      [0, 2, 3],
      [
        'صحيح. الماء والصابون يزيلان أبواغ المطثية العسيرة فعلياً.',
        'المعقم الكحولي لا يقتل أبواغ المطثية العسيرة.',
        'صحيح. القفازات جزء من احتياطات الملامسة.',
        'صحيح. الرداء يحمي الملابس أثناء الرعاية.',
        'يجب تنظيف الأجهزة المشتركة قبل استخدامها مع مريض آخر.'
      ],
      'المطثية العسيرة = احتياطات ملامسة: غسل بالماء والصابون، قفازات، رداء، أجهزة مخصصة أو منظفة.'),
  Qmr('sf',
      'أي العداوى تتطلب احتياطات العدوى المحمولة جواً مع كمامة N95 مُختبرة الملاءمة؟ اختر كل ما ينطبق.',
      [
        'السل',
        'الحصبة',
        'الإنفلونزا الموسمية',
        'إسهال المطثية العسيرة',
        'التهاب المعدة والأمعاء بالنوروفيروس'
      ],
      [0, 1],
      [
        'صحيح. السل محمول جواً - N95 أو أعلى.',
        'صحيح. الحصبة محمولة جواً - غرفة عزل وN95.',
        'الإنفلونزا تنتقل بالرذاذ - كمامة جراحية وليست جوية.',
        'المطثية العسيرة تنتقل بالملامسة لا بالهواء.',
        'النوروفيروس ينتقل بالملامسة.'
      ],
      'جوية: السل والحصبة. رذاذية: الإنفلونزا. ملامسة: المطثية العسيرة والنوروفيروس.'),
  Qmr('ba',
      'أي القراءات ضمن المعدل الطبيعي المعتاد لبالغ في راحة؟ اختر كل ما ينطبق.',
      [
        'نبض 76 نبضة في الدقيقة',
        'تنفس 16 نفساً في الدقيقة',
        'تشبع أكسجين 98 بالمئة',
        'حرارة 38.6 درجة مئوية (101.5 فهرنهايت)',
        'تشبع أكسجين 89 بالمئة'
      ],
      [0, 1, 2],
      [
        'صحيح. 60 إلى 100 نبضة طبيعي.',
        'صحيح. 12 إلى 20 نفساً طبيعي.',
        'صحيح. 95 إلى 100 بالمئة طبيعي.',
        'فوق 38 درجة مئوية (100.4 فهرنهايت) حمى.',
        '89 بالمئة منخفض ويحتاج تقييماً فورياً.'
      ],
      'العلامات الطبيعية: نبض 60-100، تنفس 12-20، تشبع أكسجين 95-100%، والحمى فوق 38 درجة.'),
  Qmr('pa',
      'مريض واعٍ وسكر دمه 61 ملغ/دل. أيها كربوهيدرات سريعة تناسب قاعدة 15-15؟ اختر كل ما ينطبق.',
      [
        'أقراص الغلوكوز (حسب جرعة العبوة)',
        'نصف كوب (4 أونصات) من عصير الفاكهة',
        'مشروب غازي عادي وليس دايت',
        'مشروب غازي دايت',
        'حفنة من مكعبات الجبن'
      ],
      [0, 1, 2],
      [
        'صحيح. أقراص الغلوكوز كربوهيدرات سريعة مقيسة.',
        'صحيح. العصير خيار قياسي بـ15 غراماً.',
        'صحيح. المشروب العادي يحتوي سكراً؛ الدايت لا يحتوي.',
        'الدايت لا يحتوي سكراً لرفع الغلوكوز.',
        'الجبن دهن وبروتين - بطيء جداً لهبوط السكر.'
      ],
      'قاعدة 15-15: 15 غرام كربوهيدرات سريعة، انتظر 15 دقيقة، أعد القياس.'),
  Qmr('pa', 'أيها من علامات السكتة الدماغية التحذيرية؟ اختر كل ما ينطبق.',
      [
        'خدر مفاجئ في الوجه أو الذراع أو الساق خاصة في جهة واحدة',
        'تشوش مفاجئ أو صعوبة في الكلام',
        'صعوبة مفاجئة في الرؤية بإحدى العينين أو كلتيهما',
        'صداع شديد مفاجئ دون سبب معروف',
        'تيبس مفاصل تدريجي على مدى أشهر'
      ],
      [0, 1, 2, 3],
      [
        'صحيح. الخدر في جهة واحدة علامة كلاسيكية.',
        'صحيح. صعوبة الكلام جزء من F.A.S.T.',
        'صحيح. تغير الرؤية المفاجئ علامة سكتة.',
        'صحيح. الصداع الشديد المفاجئ قد ينذر بسكتة.',
        'التيبس التدريجي ليس من علامات السكتة.'
      ],
      'علامات السكتة تأتي فجأة: وجه، ذراع، كلام، رؤية، مشي، صداع شديد - اتصل بالطوارئ.'),
  Qmr('ph', 'أي عبارات الترياق صحيحة؟ اختر كل ما ينطبق.',
      [
        'فيتامين K يعكس مفعول الوارفارين',
        'بروتامين سلفات يعكس مفعول الهيبارين',
        'النالوكسون يعكس تثبيط التنفس بالأفيون',
        'الأسيتيل سيستئين يعالج جرعة الباراسيتامول الزائدة',
        'الفلومازينيل يعكس مفعول الهيبارين'
      ],
      [0, 1, 2, 3],
      [
        'زوج صحيح: وارفارين - فيتامين K.',
        'زوج صحيح: هيبارين - بروتامين.',
        'صحيح. النالوكسون يعكس الأفيون.',
        'زوج صحيح: باراسيتامول - أسيتيل سيستئين.',
        'الفلومازينيل للبنزوديازيبينات لا للهيبارين.'
      ],
      'أزواج الترياق: وارفارين-فيتامين K، هيبارين-بروتامين، أفيون-نالوكسون، باراسيتامول-أسيتيل سيستئين.'),
  Qmr('ph', 'أيها ينتمي إلى الحقوق الخمسة لإعطاء الدواء؟ اختر كل ما ينطبق.',
      ['المريض الصحيح', 'الدواء الصحيح', 'الجرعة الصحيحة', 'الطريق الصحيح', 'السعر الصحيح'],
      [0, 1, 2, 3],
      [
        'المريض الصحيح من الحقوق الخمس.',
        'الدواء الصحيح من الحقوق الخمس.',
        'الجرعة الصحيحة من الحقوق الخمس.',
        'الطريق الصحيح منها؛ والوقت الصحيح هو الخامس.',
        'السعر ليس من الحقوق الخمس.'
      ],
      'الحقوق الخمسة: المريض، الدواء، الجرعة، الطريق، الوقت.'),
  Qmr('ph', 'نتيجة بوتاسيوم 6.8 مكافئ/لتر. أي العبارات صحيحة؟ اختر كل ما ينطبق.',
      [
        'هذه القيمة مرتفعة بشكل غير طبيعي',
        'قد تظهر موجات T مدببة في تخطيط القلب',
        'مراقبة القلب مناسبة',
        'موجة U البارزة هي سمة ارتفاع البوتاسيوم',
        'ارتفاع البوتاسيوم لا يؤثر في القلب'
      ],
      [0, 1, 2],
      [
        'صحيح. 6.8 مكافئ/لتر في نطاق فرط البوتاسيوم الشديد.',
        'صحيح. موجات T المدببة علامة كلاسيكية.',
        'صحيح. فرط البوتاسيوم الشديد قد يسبب اضطراب نظم - راقب.',
        'موجات U تشير إلى انخفاض البوتاسيوم لا ارتفاعه.',
        'خطورة فرط البوتاسيوم تحديداً بسبب آثاره القلبية.'
      ],
      'فرط بوتاسيوم الدم: موجات T مدببة، خطر اضطراب النظم، مراقبة قلبية.'),
  Qmr('ex', 'أي العبارات عن اختبار NCLEX-RN الحقيقي صحيحة؟ اختر كل ما ينطبق.',
      [
        'هو اختبار تكيفي محوسب',
        'يجيب المرشحون عن 85 إلى 150 سؤالاً',
        'لا توجد نسبة ثابتة من الإجابات الصحيحة للنجاح',
        'يحصل كل مرشح على مجموعة الأسئلة نفسها',
        'يتضمن دراسات حالة للحكم السريري'
      ],
      [0, 1, 2, 4],
      [
        'صحيح. الاختبار يتكيف مع المرشح.',
        'صحيح. 85 كحد أدنى و150 كحد أقصى.',
        'صحيح. النجاح يقاس بمعيار النجاح لا بنسبة مئوية.',
        'كل مرشح يحصل على مجموعة تكيفية مختلفة.',
        'صحيح. دراسات الحالة تقيس الحكم السريري.'
      ],
      'الاختبار تكيفي: طول متغير، لا نسبة نجاح ثابتة، ويتضمن دراسات حالة.'),
  Qmr('pa',
      'مريض أصيب بشرى وأزيز وهبوط ضغط بعد حقنة. ما خطوات الخط الأول المناسبة؟ اختر كل ما ينطبق.',
      [
        'إعطاء إبينفرين عضلي في الفخذ الأمامي الجانبي',
        'البدء بمضاد هيستامين فموي والمراقبة طوال الليل',
        'طلب المساعدة الطارئة',
        'إعطاء كورتيكوستيرويد فموي كعلاج وحيد',
        'توثيق التفاعل قبل علاجه'
      ],
      [0, 2],
      [
        'صحيح. الإبينفرين العضلي هو الخط الأول للتأق.',
        'مضادات الهيستامين وحدها لا تعالج انهيار المجرى الهوائي أو الدورة الدموية.',
        'صحيح. التأق حالة طارئة - اطلب المساعدة.',
        'الستيرويدات بطيئة جداً لتكون خطاً أول.',
        'وثّق بعد العلاج وليس قبله أبداً.'
      ],
      'التأق: إبينفرين عضلي أولاً واطلب المساعدة - مضادات الهيستامين والستيرويدات إضافية فقط.'),
];

List<Qmr> mrBankFor(String locale) => switch (locale) {
      'ar' => bankMrAr,
      _ => bankMrEn,
    };
