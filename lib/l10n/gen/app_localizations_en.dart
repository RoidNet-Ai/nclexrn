// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NCLEX-RN Prep';

  @override
  String get tagline =>
      'Practice questions with clear reasons for every answer';

  @override
  String get tabPractice => 'Rounds';

  @override
  String get tabExam => 'Mock exam';

  @override
  String get tabReview => 'Mistakes';

  @override
  String get tabProgress => 'Progress';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get startPractice => 'Start practice';

  @override
  String get nextGen => 'Next-Gen practice';

  @override
  String get nextGenNote => 'Select all that apply, like the real exam';

  @override
  String freeOfTotal(int free, int total) {
    return '$free free of $total questions';
  }

  @override
  String openCount(int open) {
    return '$open open';
  }

  @override
  String lockedCount(int locked) {
    return '$locked locked';
  }

  @override
  String get proUnlockAll => 'Pro opens every question and removes ads';

  @override
  String get seePro => 'See Pro plans';

  @override
  String watchAdUnlock(int count) {
    return 'Watch a video, open +$count questions';
  }

  @override
  String get adNotReady => 'No video is ready now. Try again in a moment.';

  @override
  String unlockedNow(int count) {
    return 'Done. $count more questions are open in this topic.';
  }

  @override
  String get chooseTopic => 'Patient rooms';

  @override
  String get allTopics => 'All topics';

  @override
  String get topicSf => 'Safety and infection control';

  @override
  String get topicBa => 'Assessment and basics';

  @override
  String get topicPh => 'Pharmacology';

  @override
  String get topicPa => 'Priority and emergencies';

  @override
  String get topicEx => 'The NCLEX-RN exam';

  @override
  String get disclaimer =>
      'Independent study app. Not affiliated with or endorsed by NCSBN. NCLEX is a registered trademark of NCSBN. Questions are original study aids, not clinical advice and not a substitute for official study material. Always follow your facility policy and current references.';

  @override
  String get examTitle => 'Mock exam';

  @override
  String examIntro(int count, int minutes, int percent) {
    return '$count questions, $minutes minutes. Target: $percent%.';
  }

  @override
  String get startExam => 'Start mock exam';

  @override
  String lastBest(int last, int best) {
    return 'Last: $last%   Best: $best%';
  }

  @override
  String get examFactsTitle => 'The real NCLEX-RN (NCSBN, 2026 test plan)';

  @override
  String get examFacts =>
      'A computer adaptive test: 85 to 150 questions in up to 5 hours, with no fixed percentage pass mark. Next-Gen questions include case studies and select-all-that-apply, scored with 0/1, +/- or rationale rules. Category shares: Management of Care 15-21%, Safety and Infection Prevention and Control 10-16%, Health Promotion and Maintenance 6-12%, Psychosocial Integrity 6-12%, Basic Care and Comfort 6-12%, Pharmacological and Parenteral Therapies 13-19%, Reduction of Risk Potential 9-15%, Physiological Adaptation 11-17%. This mock is a fixed practice quiz with an app target of 70%. It does not predict your real result.';

  @override
  String get reviewTitle => 'Mistakes review';

  @override
  String get reviewEmpty =>
      'No mistakes yet. Questions you miss appear here until you answer them correctly.';

  @override
  String reviewCount(int count) {
    return '$count questions to review';
  }

  @override
  String get startReview => 'Review mistakes';

  @override
  String get readiness => 'Your readiness';

  @override
  String readyAt(int percent) {
    return 'Ready at $percent%';
  }

  @override
  String get notStarted => 'not started';

  @override
  String overallEstimate(String value) {
    return 'Overall: $value';
  }

  @override
  String get readinessNote =>
      'This is an app estimate from your practice. It is not a prediction of your real exam result.';

  @override
  String questionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get selectAll => 'Select all that apply';

  @override
  String get submit => 'Submit';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get correctAnswer => 'Correct answer:';

  @override
  String get whyTitle => 'Why each answer?';

  @override
  String get teachPoint => 'Teaching point';

  @override
  String get mrNote =>
      'Partial credit: +1 for each correct option you pick, -1 for each wrong one, never below zero.';

  @override
  String get yourScore => 'Your score';

  @override
  String get passed => 'Target reached';

  @override
  String get notPassed => 'Below target';

  @override
  String get scoreByTopic => 'Score by topic';

  @override
  String get backHome => 'Back to home';

  @override
  String timeLeft(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get onboarding1Title => 'Start your patient rounds';

  @override
  String get onboarding1Body =>
      'Each topic is a patient room. Tap a room and 10 questions start at once, with a clear reason for every answer.';

  @override
  String get onboarding2Title => 'Check the vitals, fix mistakes';

  @override
  String get onboarding2Body =>
      'Wrong questions come back in Mistakes until you get them right. Progress shows readiness for every room.';

  @override
  String get onboarding3Title => 'Free to start';

  @override
  String get onboarding3Body =>
      '35% of every topic is free. Watch a video to open 10 more questions, or go Pro to open everything and remove ads.';

  @override
  String get continueButton => 'Continue';

  @override
  String get startNow => 'Start now';

  @override
  String get skip => 'Skip';

  @override
  String get paywallTitle => 'Open every question';

  @override
  String get paywallBody =>
      'Every patient room, all Next-Gen case studies, full mock exams, and no ads. Calm, simple, one step at a time.';

  @override
  String get discountTitle => 'One-time discount';

  @override
  String get discountBody =>
      'Same Pro access, lower price. This offer is shown once.';

  @override
  String get planWeekly => 'Weekly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String get planYearlyDiscount => 'Yearly (discount)';

  @override
  String get planLifetimeDiscount => 'Lifetime (discount)';

  @override
  String get bestValue => 'Best value';

  @override
  String get renewsWeekly => 'Renews every week until you cancel';

  @override
  String get renewsMonthly => 'Renews every month until you cancel';

  @override
  String get renewsYearly => 'Renews every year until you cancel';

  @override
  String get lifetimeNote => 'Pay once. Yours forever.';

  @override
  String get buyNow => 'Continue';

  @override
  String get restore => 'Restore purchase';

  @override
  String get restoreDone => 'Purchase restored. Pro is active.';

  @override
  String get restoreNone => 'No previous purchase found for this account.';

  @override
  String get purchaseFailed =>
      'Purchase did not complete. Nothing was charged by the app; try again.';

  @override
  String get plansLoading => 'Loading plans from the store...';

  @override
  String get plansUnavailable =>
      'Plans are not available right now. Check your connection and try again. Free questions stay open.';

  @override
  String get legalSub =>
      'Weekly, monthly and yearly plans renew automatically at the price shown until you cancel. Payment is charged to your store account. Manage or cancel any time in your store account settings.';

  @override
  String get termsPrivacy => 'Terms of Use and Privacy Policy are in Settings.';

  @override
  String get lockedTitle => 'This part is locked';

  @override
  String get lockedBody =>
      'You finished the open questions in this topic. Watch a video to open 10 more, or go Pro to open everything.';

  @override
  String get notNow => 'Not now';

  @override
  String get proActive => 'Pro is active. Thank you!';

  @override
  String get adLabel => 'Ad';

  @override
  String get tapToStart => 'Tap anywhere on the card to start';

  @override
  String get flagQuestion => 'Flag for review';

  @override
  String get flaggedTitle => 'Flagged questions';

  @override
  String get flaggedEmpty => 'Tap the flag on any question to save it here.';

  @override
  String get startFlagged => 'Review flagged';

  @override
  String get weakDrill => 'Train my weakest topic';

  @override
  String get reviewAnswers => 'Review your answers';

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get correctMark => 'Correct';

  @override
  String get wrongMark => 'Not correct';

  @override
  String get roundsTitle => 'Today\'s patient rounds';

  @override
  String get roundsSub =>
      'Visit each room. Answer 10 questions, learn why, then move to the next patient.';

  @override
  String roomLabel(int n) {
    return 'Room $n';
  }

  @override
  String get startRound => 'Start this round';

  @override
  String get caseStudyTitle => 'Next-Gen case studies';

  @override
  String get vitalsFree => 'Free';

  @override
  String get vitalsOpen => 'Open';

  @override
  String get vitalsLocked => 'Locked';
}
