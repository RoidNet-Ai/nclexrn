/// UI strings. Locale tables hold every user-visible string (no hardcoded UI text).
class S {
  S(this.code);
  final String code;

  static const _en = {
    'next': 'Next',
    'restart': 'Done',
    'result_title': 'Your score',
    'questions_count': 'questions',
    'language': 'Language',
    'subject': 'Topic',
    'all': 'All topics',
    'start': 'Start practice',
    'correct_is': 'Correct answer:',
    'passed': 'PASSED',
    'failed': 'NOT PASSED',
    'pass_rule': 'Pass mark:',
    'exam_title': 'Mock exam',
    'minutes': 'minutes',
    'last': 'Last',
    'best': 'Best',
    'start_exam': 'Start mock exam',
    'review_title': 'Mistakes review',
    'review_empty': 'No mistakes to review yet. Questions you miss appear here until you answer them correctly.',
    'start_review': 'Review mistakes',
    'readiness': 'Exam readiness',
    'ready_at': 'Ready at',
    'not_started': 'not started',
    'tab_practice': 'Practice',
    'tab_exam': 'Mock exam',
    'tab_review': 'Mistakes',
    'tab_progress': 'Progress',
    'app_name': 'NCLEX-RN Prep',
    'tagline': 'Original NCLEX-RN style practice questions with rationales',
    'disclaimer': 'Independent study app. Not affiliated with or endorsed by NCSBN. NCLEX is a registered trademark of NCSBN. Questions are original study aids and are not clinical advice; always follow your facility policy and current references.',
    't_sf': 'Safety and infection control',
    't_ba': 'Assessment and basics',
    't_ph': 'Pharmacology',
    't_pa': 'Priority and emergencies',
    't_ex': 'The NCLEX-RN exam',
  };

  static const _ar = {
    'next': 'التالي',
    'restart': 'تم',
    'result_title': 'نتيجتك',
    'questions_count': 'سؤالاً',
    'language': 'اللغة',
    'subject': 'الموضوع',
    'all': 'كل المواضيع',
    'start': 'ابدأ التدريب',
    'correct_is': 'الإجابة الصحيحة:',
    'passed': 'ناجح',
    'failed': 'لم تنجح',
    'pass_rule': 'درجة النجاح:',
    'exam_title': 'اختبار تجريبي',
    'minutes': 'دقيقة',
    'last': 'الأخير',
    'best': 'الأفضل',
    'start_exam': 'ابدأ الاختبار التجريبي',
    'review_title': 'مراجعة الأخطاء',
    'review_empty': 'لا أخطاء للمراجعة بعد. الأسئلة التي تخطئ فيها تظهر هنا حتى تجيب عنها بشكل صحيح.',
    'start_review': 'راجع الأخطاء',
    'readiness': 'جاهزيتك للاختبار',
    'ready_at': 'الجاهزية عند',
    'not_started': 'لم تبدأ',
    'tab_practice': 'تدريب',
    'tab_exam': 'اختبار',
    'tab_review': 'الأخطاء',
    'tab_progress': 'التقدم',
    'app_name': 'NCLEX-RN Prep',
    'tagline': 'أسئلة تدريب أصلية بنمط NCLEX-RN مع التعليلات',
    'disclaimer': 'تطبيق دراسة مستقل، غير تابع لـ NCSBN ولا معتمد منها. NCLEX علامة تجارية مسجلة لـ NCSBN. الأسئلة أصلية للمذاكرة وليست نصيحة سريرية؛ اتبع دائماً سياسة منشأتك والمراجع الحديثة.',
    't_sf': 'السلامة ومكافحة العدوى',
    't_ba': 'التقييم والأساسيات',
    't_ph': 'الأدوية',
    't_pa': 'الأولويات والطوارئ',
    't_ex': 'اختبار NCLEX-RN',
  };

  static const _tables = {'en': _en, 'ar': _ar};

  String t(String k) => _tables[code]?[k] ?? _tables['en']![k] ?? k;

  /// Full table for a locale, for tests that must not hit the EN fallback.
  static Map<String, String> table(String code) => _tables[code]!;
}
