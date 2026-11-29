import 'package:material_ui/material_ui.dart';

/// Single source for app-wide values (no hardcoded rules elsewhere).
class AppConfig {
  static const packageName = 'com.roidnet.nclexrn';
  static const seed = Color(0xFF0F766E);
  static const defaultLocale = 'en';

  /// Mock exam rule. The real NCLEX-RN has no fixed percentage pass mark (NCSBN test plan):
  /// https://www.ncsbn.org/public-files/2026_rn_test-plan.pdf
  /// This 25-question mock uses an app-defined 70% readiness target.
  static const examQuestions = 25;
  static const examMinutes = 40;
  static const num passPercent = 70;

  /// Time for a mock exam of [n] questions, scaled from the real exam.
  static int examSeconds(int n) => (n * examMinutes * 60 / examQuestions).round();

  /// Practice sessions use this many questions.
  static const practiceQuestions = 10;

  /// Readiness shown as "ready" at or above this percent per topic.
  static const num readyPercent = passPercent;
}
