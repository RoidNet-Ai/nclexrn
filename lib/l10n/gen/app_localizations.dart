import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'NCLEX-RN Prep'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Practice questions with clear reasons for every answer'**
  String get tagline;

  /// No description provided for @tabPractice.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get tabPractice;

  /// No description provided for @tabExam.
  ///
  /// In en, this message translates to:
  /// **'Mock exam'**
  String get tabExam;

  /// No description provided for @tabReview.
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get tabReview;

  /// No description provided for @tabProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get tabProgress;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @startPractice.
  ///
  /// In en, this message translates to:
  /// **'Start practice'**
  String get startPractice;

  /// No description provided for @nextGen.
  ///
  /// In en, this message translates to:
  /// **'Next-Gen practice'**
  String get nextGen;

  /// No description provided for @nextGenNote.
  ///
  /// In en, this message translates to:
  /// **'Select all that apply, like the real exam'**
  String get nextGenNote;

  /// No description provided for @freeOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{free} free of {total} questions'**
  String freeOfTotal(int free, int total);

  /// No description provided for @openCount.
  ///
  /// In en, this message translates to:
  /// **'{open} open'**
  String openCount(int open);

  /// No description provided for @lockedCount.
  ///
  /// In en, this message translates to:
  /// **'{locked} locked'**
  String lockedCount(int locked);

  /// No description provided for @proUnlockAll.
  ///
  /// In en, this message translates to:
  /// **'Pro opens every question and removes ads'**
  String get proUnlockAll;

  /// No description provided for @seePro.
  ///
  /// In en, this message translates to:
  /// **'See Pro plans'**
  String get seePro;

  /// No description provided for @watchAdUnlock.
  ///
  /// In en, this message translates to:
  /// **'Watch a video, open +{count} questions'**
  String watchAdUnlock(int count);

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'No video is ready now. Try again in a moment.'**
  String get adNotReady;

  /// No description provided for @unlockedNow.
  ///
  /// In en, this message translates to:
  /// **'Done. {count} more questions are open in this topic.'**
  String unlockedNow(int count);

  /// No description provided for @chooseTopic.
  ///
  /// In en, this message translates to:
  /// **'Patient rooms'**
  String get chooseTopic;

  /// No description provided for @allTopics.
  ///
  /// In en, this message translates to:
  /// **'All topics'**
  String get allTopics;

  /// No description provided for @topicSf.
  ///
  /// In en, this message translates to:
  /// **'Safety and infection control'**
  String get topicSf;

  /// No description provided for @topicBa.
  ///
  /// In en, this message translates to:
  /// **'Assessment and basics'**
  String get topicBa;

  /// No description provided for @topicPh.
  ///
  /// In en, this message translates to:
  /// **'Pharmacology'**
  String get topicPh;

  /// No description provided for @topicPa.
  ///
  /// In en, this message translates to:
  /// **'Priority and emergencies'**
  String get topicPa;

  /// No description provided for @topicEx.
  ///
  /// In en, this message translates to:
  /// **'The NCLEX-RN exam'**
  String get topicEx;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Independent study app. Not affiliated with or endorsed by NCSBN. NCLEX is a registered trademark of NCSBN. Questions are original study aids, not clinical advice and not a substitute for official study material. Always follow your facility policy and current references.'**
  String get disclaimer;

  /// No description provided for @examTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock exam'**
  String get examTitle;

  /// No description provided for @examIntro.
  ///
  /// In en, this message translates to:
  /// **'{count} questions, {minutes} minutes. Target: {percent}%.'**
  String examIntro(int count, int minutes, int percent);

  /// No description provided for @startExam.
  ///
  /// In en, this message translates to:
  /// **'Start mock exam'**
  String get startExam;

  /// No description provided for @lastBest.
  ///
  /// In en, this message translates to:
  /// **'Last: {last}%   Best: {best}%'**
  String lastBest(int last, int best);

  /// No description provided for @examFactsTitle.
  ///
  /// In en, this message translates to:
  /// **'The real NCLEX-RN (NCSBN, 2026 test plan)'**
  String get examFactsTitle;

  /// No description provided for @examFacts.
  ///
  /// In en, this message translates to:
  /// **'A computer adaptive test: 85 to 150 questions in up to 5 hours, with no fixed percentage pass mark. Next-Gen questions include case studies and select-all-that-apply, scored with 0/1, +/- or rationale rules. Category shares: Management of Care 15-21%, Safety and Infection Prevention and Control 10-16%, Health Promotion and Maintenance 6-12%, Psychosocial Integrity 6-12%, Basic Care and Comfort 6-12%, Pharmacological and Parenteral Therapies 13-19%, Reduction of Risk Potential 9-15%, Physiological Adaptation 11-17%. This mock is a fixed practice quiz with an app target of 70%. It does not predict your real result.'**
  String get examFacts;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Mistakes review'**
  String get reviewTitle;

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No mistakes yet. Questions you miss appear here until you answer them correctly.'**
  String get reviewEmpty;

  /// No description provided for @reviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions to review'**
  String reviewCount(int count);

  /// No description provided for @startReview.
  ///
  /// In en, this message translates to:
  /// **'Review mistakes'**
  String get startReview;

  /// No description provided for @readiness.
  ///
  /// In en, this message translates to:
  /// **'Your readiness'**
  String get readiness;

  /// No description provided for @readyAt.
  ///
  /// In en, this message translates to:
  /// **'Ready at {percent}%'**
  String readyAt(int percent);

  /// No description provided for @notStarted.
  ///
  /// In en, this message translates to:
  /// **'not started'**
  String get notStarted;

  /// No description provided for @overallEstimate.
  ///
  /// In en, this message translates to:
  /// **'Overall: {value}'**
  String overallEstimate(String value);

  /// No description provided for @readinessNote.
  ///
  /// In en, this message translates to:
  /// **'This is an app estimate from your practice. It is not a prediction of your real exam result.'**
  String get readinessNote;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionOf(int current, int total);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all that apply'**
  String get selectAll;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer:'**
  String get correctAnswer;

  /// No description provided for @whyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why each answer?'**
  String get whyTitle;

  /// No description provided for @teachPoint.
  ///
  /// In en, this message translates to:
  /// **'Teaching point'**
  String get teachPoint;

  /// No description provided for @mrNote.
  ///
  /// In en, this message translates to:
  /// **'Partial credit: +1 for each correct option you pick, -1 for each wrong one, never below zero.'**
  String get mrNote;

  /// No description provided for @yourScore.
  ///
  /// In en, this message translates to:
  /// **'Your score'**
  String get yourScore;

  /// No description provided for @passed.
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get passed;

  /// No description provided for @notPassed.
  ///
  /// In en, this message translates to:
  /// **'Below target'**
  String get notPassed;

  /// No description provided for @scoreByTopic.
  ///
  /// In en, this message translates to:
  /// **'Score by topic'**
  String get scoreByTopic;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{minutes}:{seconds}'**
  String timeLeft(String minutes, String seconds);

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Start your patient rounds'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Each topic is a patient room. Tap a room and 10 questions start at once, with a clear reason for every answer.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Check the vitals, fix mistakes'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Wrong questions come back in Mistakes until you get them right. Progress shows readiness for every room.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Free to start'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'35% of every topic is free. Watch a video to open 10 more questions, or go Pro to open everything and remove ads.'**
  String get onboarding3Body;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startNow;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Open every question'**
  String get paywallTitle;

  /// No description provided for @paywallBody.
  ///
  /// In en, this message translates to:
  /// **'Every patient room, all Next-Gen case studies, full mock exams, and no ads. Calm, simple, one step at a time.'**
  String get paywallBody;

  /// No description provided for @discountTitle.
  ///
  /// In en, this message translates to:
  /// **'One-time discount'**
  String get discountTitle;

  /// No description provided for @discountBody.
  ///
  /// In en, this message translates to:
  /// **'Same Pro access, lower price. This offer is shown once.'**
  String get discountBody;

  /// No description provided for @planWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get planWeekly;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get planLifetime;

  /// No description provided for @planYearlyDiscount.
  ///
  /// In en, this message translates to:
  /// **'Yearly (discount)'**
  String get planYearlyDiscount;

  /// No description provided for @planLifetimeDiscount.
  ///
  /// In en, this message translates to:
  /// **'Lifetime (discount)'**
  String get planLifetimeDiscount;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get bestValue;

  /// No description provided for @renewsWeekly.
  ///
  /// In en, this message translates to:
  /// **'Renews every week until you cancel'**
  String get renewsWeekly;

  /// No description provided for @renewsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Renews every month until you cancel'**
  String get renewsMonthly;

  /// No description provided for @renewsYearly.
  ///
  /// In en, this message translates to:
  /// **'Renews every year until you cancel'**
  String get renewsYearly;

  /// No description provided for @lifetimeNote.
  ///
  /// In en, this message translates to:
  /// **'Pay once. Yours forever.'**
  String get lifetimeNote;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get buyNow;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get restore;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Purchase restored. Pro is active.'**
  String get restoreDone;

  /// No description provided for @restoreNone.
  ///
  /// In en, this message translates to:
  /// **'No previous purchase found for this account.'**
  String get restoreNone;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase did not complete. Nothing was charged by the app; try again.'**
  String get purchaseFailed;

  /// No description provided for @plansLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading plans from the store...'**
  String get plansLoading;

  /// No description provided for @plansUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plans are not available right now. Check your connection and try again. Free questions stay open.'**
  String get plansUnavailable;

  /// No description provided for @legalSub.
  ///
  /// In en, this message translates to:
  /// **'Weekly, monthly and yearly plans renew automatically at the price shown until you cancel. Payment is charged to your store account. Manage or cancel any time in your store account settings.'**
  String get legalSub;

  /// No description provided for @termsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use and Privacy Policy are in Settings.'**
  String get termsPrivacy;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This part is locked'**
  String get lockedTitle;

  /// No description provided for @lockedBody.
  ///
  /// In en, this message translates to:
  /// **'You finished the open questions in this topic. Watch a video to open 10 more, or go Pro to open everything.'**
  String get lockedBody;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Pro is active. Thank you!'**
  String get proActive;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adLabel;

  /// No description provided for @tapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere on the card to start'**
  String get tapToStart;

  /// No description provided for @flagQuestion.
  ///
  /// In en, this message translates to:
  /// **'Flag for review'**
  String get flagQuestion;

  /// No description provided for @flaggedTitle.
  ///
  /// In en, this message translates to:
  /// **'Flagged questions'**
  String get flaggedTitle;

  /// No description provided for @flaggedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap the flag on any question to save it here.'**
  String get flaggedEmpty;

  /// No description provided for @startFlagged.
  ///
  /// In en, this message translates to:
  /// **'Review flagged'**
  String get startFlagged;

  /// No description provided for @weakDrill.
  ///
  /// In en, this message translates to:
  /// **'Train my weakest topic'**
  String get weakDrill;

  /// No description provided for @reviewAnswers.
  ///
  /// In en, this message translates to:
  /// **'Review your answers'**
  String get reviewAnswers;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @correctMark.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctMark;

  /// No description provided for @wrongMark.
  ///
  /// In en, this message translates to:
  /// **'Not correct'**
  String get wrongMark;

  /// No description provided for @roundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s patient rounds'**
  String get roundsTitle;

  /// No description provided for @roundsSub.
  ///
  /// In en, this message translates to:
  /// **'Visit each room. Answer 10 questions, learn why, then move to the next patient.'**
  String get roundsSub;

  /// No description provided for @roomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room {n}'**
  String roomLabel(int n);

  /// No description provided for @startRound.
  ///
  /// In en, this message translates to:
  /// **'Start this round'**
  String get startRound;

  /// No description provided for @caseStudyTitle.
  ///
  /// In en, this message translates to:
  /// **'Next-Gen case studies'**
  String get caseStudyTitle;

  /// No description provided for @vitalsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get vitalsFree;

  /// No description provided for @vitalsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get vitalsOpen;

  /// No description provided for @vitalsLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get vitalsLocked;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
