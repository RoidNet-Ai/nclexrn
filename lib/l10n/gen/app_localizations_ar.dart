// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'NCLEX-RN Prep';

  @override
  String get tagline => 'أسئلة تدريب مع سبب واضح لكل إجابة';

  @override
  String get tabPractice => 'الجولات';

  @override
  String get tabExam => 'اختبار تجريبي';

  @override
  String get tabReview => 'الأخطاء';

  @override
  String get tabProgress => 'التقدم';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get startPractice => 'ابدأ التدريب';

  @override
  String get nextGen => 'تدريب الجيل الجديد';

  @override
  String get nextGenNote => 'اختر كل ما ينطبق، مثل الاختبار الحقيقي';

  @override
  String freeOfTotal(int free, int total) {
    return '$free مجاني من $total سؤال';
  }

  @override
  String openCount(int open) {
    return '$open مفتوح';
  }

  @override
  String lockedCount(int locked) {
    return '$locked مقفل';
  }

  @override
  String get proUnlockAll => 'Pro يفتح كل الأسئلة ويزيل الإعلانات';

  @override
  String get seePro => 'شاهد خطط Pro';

  @override
  String watchAdUnlock(int count) {
    return 'شاهد فيديو وافتح +$count أسئلة';
  }

  @override
  String get adNotReady => 'لا يوجد فيديو جاهز الآن. حاول بعد قليل.';

  @override
  String unlockedNow(int count) {
    return 'تم. فُتح $count أسئلة إضافية في هذا الموضوع.';
  }

  @override
  String get chooseTopic => 'غرف المرضى';

  @override
  String get allTopics => 'كل المواضيع';

  @override
  String get topicSf => 'السلامة ومكافحة العدوى';

  @override
  String get topicBa => 'التقييم والأساسيات';

  @override
  String get topicPh => 'الأدوية';

  @override
  String get topicPa => 'الأولويات والطوارئ';

  @override
  String get topicEx => 'اختبار NCLEX-RN';

  @override
  String get disclaimer =>
      'تطبيق دراسة مستقل، غير تابع لـ NCSBN ولا معتمد منها. NCLEX علامة تجارية مسجلة لـ NCSBN. الأسئلة أصلية للمذاكرة، وليست نصيحة سريرية ولا بديلًا عن مواد الدراسة الرسمية. اتبع دائمًا سياسة منشأتك والمراجع الحديثة.';

  @override
  String get examTitle => 'اختبار تجريبي';

  @override
  String examIntro(int count, int minutes, int percent) {
    return '$count سؤال، $minutes دقيقة. الهدف: $percent%.';
  }

  @override
  String get startExam => 'ابدأ الاختبار التجريبي';

  @override
  String lastBest(int last, int best) {
    return 'الأخير: $last%   الأفضل: $best%';
  }

  @override
  String get examFactsTitle => 'اختبار NCLEX-RN الحقيقي (NCSBN، خطة 2026)';

  @override
  String get examFacts =>
      'اختبار تكيفي بالحاسوب: من 85 إلى 150 سؤالًا خلال 5 ساعات كحد أقصى، ولا توجد نسبة نجاح ثابتة. أسئلة الجيل الجديد تشمل دراسات حالة واختيار كل ما ينطبق، وتُحسب بقواعد 0/1 أو +/- أو المنطق. حصص الفئات: إدارة الرعاية 15-21%، السلامة ومكافحة العدوى 10-16%، تعزيز الصحة والمحافظة عليها 6-12%، السلامة النفسية الاجتماعية 6-12%، الرعاية والراحة الأساسية 6-12%، العلاجات الدوائية والحقنية 13-19%، خفض احتمالات المخاطر 9-15%، التكيف الفسيولوجي 11-17%. هذا الاختبار التجريبي تدريب ثابت وهدف التطبيق 70%. لا يتنبأ بنتيجتك الحقيقية.';

  @override
  String get reviewTitle => 'مراجعة الأخطاء';

  @override
  String get reviewEmpty =>
      'لا أخطاء بعد. الأسئلة التي تخطئ فيها تظهر هنا حتى تجيب عنها بشكل صحيح.';

  @override
  String reviewCount(int count) {
    return '$count سؤال للمراجعة';
  }

  @override
  String get startReview => 'راجع الأخطاء';

  @override
  String get readiness => 'جاهزيتك';

  @override
  String readyAt(int percent) {
    return 'الجاهزية عند $percent%';
  }

  @override
  String get notStarted => 'لم تبدأ';

  @override
  String overallEstimate(String value) {
    return 'العام: $value';
  }

  @override
  String get readinessNote =>
      'هذا تقدير من التطبيق بناءً على تدريبك. ليس تنبؤًا بنتيجتك في الاختبار الحقيقي.';

  @override
  String questionOf(int current, int total) {
    return 'السؤال $current من $total';
  }

  @override
  String get selectAll => 'اختر كل ما ينطبق';

  @override
  String get submit => 'إرسال';

  @override
  String get next => 'التالي';

  @override
  String get done => 'تم';

  @override
  String get correctAnswer => 'الإجابة الصحيحة:';

  @override
  String get whyTitle => 'لماذا كل إجابة؟';

  @override
  String get teachPoint => 'نقطة تعليمية';

  @override
  String get mrNote =>
      'رصيد جزئي: +1 لكل خيار صحيح تختاره، -1 لكل خيار خاطئ، ولا ينزل عن صفر.';

  @override
  String get yourScore => 'نتيجتك';

  @override
  String get passed => 'وصلت إلى الهدف';

  @override
  String get notPassed => 'أقل من الهدف';

  @override
  String get scoreByTopic => 'النتيجة حسب الموضوع';

  @override
  String get backHome => 'عودة إلى الرئيسية';

  @override
  String timeLeft(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get onboarding1Title => 'ابدأ جولة المرضى';

  @override
  String get onboarding1Body =>
      'كل موضوع غرفة مريض. اضغط على الغرفة لتبدأ 10 أسئلة فورًا، مع سبب واضح لكل إجابة.';

  @override
  String get onboarding2Title => 'تابع المؤشرات وصحّح الأخطاء';

  @override
  String get onboarding2Body =>
      'الأسئلة الخاطئة تعود في الأخطاء حتى تجيب عنها بشكل صحيح. والتقدم يوضح جاهزيتك في كل غرفة.';

  @override
  String get onboarding3Title => 'ابدأ مجانًا';

  @override
  String get onboarding3Body =>
      '35% من كل موضوع مجاني. شاهد فيديو لفتح 10 أسئلة إضافية، أو اشترك في Pro لفتح كل شيء وإزالة الإعلانات.';

  @override
  String get continueButton => 'متابعة';

  @override
  String get startNow => 'ابدأ الآن';

  @override
  String get skip => 'تخطي';

  @override
  String get paywallTitle => 'افتح كل الأسئلة';

  @override
  String get paywallBody =>
      'كل غرف المرضى، وكل دراسات حالة الجيل الجديد، واختبارات تجريبية كاملة، وبلا إعلانات. بهدوء وبساطة، خطوة بخطوة.';

  @override
  String get discountTitle => 'خصم لمرة واحدة';

  @override
  String get discountBody =>
      'نفس مزايا Pro بسعر أقل. يظهر هذا العرض مرة واحدة.';

  @override
  String get planWeekly => 'أسبوعي';

  @override
  String get planMonthly => 'شهري';

  @override
  String get planYearly => 'سنوي';

  @override
  String get planLifetime => 'مدى الحياة';

  @override
  String get planYearlyDiscount => 'سنوي (خصم)';

  @override
  String get planLifetimeDiscount => 'مدى الحياة (خصم)';

  @override
  String get bestValue => 'أفضل قيمة';

  @override
  String get renewsWeekly => 'يتجدد كل أسبوع حتى تلغي';

  @override
  String get renewsMonthly => 'يتجدد كل شهر حتى تلغي';

  @override
  String get renewsYearly => 'يتجدد كل سنة حتى تلغي';

  @override
  String get lifetimeNote => 'ادفع مرة واحدة. لك دائمًا.';

  @override
  String get buyNow => 'متابعة';

  @override
  String get restore => 'استعادة الشراء';

  @override
  String get restoreDone => 'تمت استعادة الشراء. Pro مفعّل.';

  @override
  String get restoreNone => 'لم نجد شراءً سابقًا لهذا الحساب.';

  @override
  String get purchaseFailed => 'لم يكتمل الشراء. حاول مرة أخرى.';

  @override
  String get plansLoading => 'جارٍ تحميل الخطط من المتجر...';

  @override
  String get plansUnavailable =>
      'الخطط غير متاحة الآن. تحقق من الاتصال وحاول مرة أخرى. الأسئلة المجانية تبقى مفتوحة.';

  @override
  String get legalSub =>
      'الخطط الأسبوعية والشهرية والسنوية تتجدد تلقائيًا بالسعر المعروض حتى تلغي. يُخصم الدفع من حساب المتجر. يمكنك الإدارة أو الإلغاء في أي وقت من إعدادات حساب المتجر.';

  @override
  String get termsPrivacy => 'شروط الاستخدام وسياسة الخصوصية في الإعدادات.';

  @override
  String get lockedTitle => 'هذا الجزء مقفل';

  @override
  String get lockedBody =>
      'أنهيت الأسئلة المفتوحة في هذا الموضوع. شاهد فيديو لفتح 10 أسئلة إضافية، أو اشترك في Pro لفتح كل شيء.';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get proActive => 'Pro مفعّل. شكرًا لك!';

  @override
  String get adLabel => 'إعلان';

  @override
  String get tapToStart => 'اضغط في أي مكان على البطاقة للبدء';

  @override
  String get flagQuestion => 'علّم للمراجعة';

  @override
  String get flaggedTitle => 'الأسئلة المعلّمة';

  @override
  String get flaggedEmpty => 'اضغط العلم في أي سؤال لحفظه هنا.';

  @override
  String get startFlagged => 'راجع المعلّمة';

  @override
  String get weakDrill => 'درّب أضعف موضوع عندي';

  @override
  String get reviewAnswers => 'راجع إجاباتك';

  @override
  String get yourAnswer => 'إجابتك';

  @override
  String get correctMark => 'صحيحة';

  @override
  String get wrongMark => 'غير صحيحة';

  @override
  String get roundsTitle => 'جولة المرضى اليوم';

  @override
  String get roundsSub =>
      'زر كل غرفة. أجب عن 10 أسئلة، وتعلّم السبب، ثم انتقل إلى المريض التالي.';

  @override
  String roomLabel(int n) {
    return 'غرفة $n';
  }

  @override
  String get startRound => 'ابدأ هذه الجولة';

  @override
  String get caseStudyTitle => 'دراسات حالة الجيل الجديد';

  @override
  String get vitalsFree => 'مجاني';

  @override
  String get vitalsOpen => 'مفتوح';

  @override
  String get vitalsLocked => 'مقفل';
}
