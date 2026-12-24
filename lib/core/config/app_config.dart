import 'package:material_ui/material_ui.dart';
import '../ads/ad_config.dart';

/// Single source for every app-wide value. Nothing is hardcoded in widgets.
class AppConfig {
  AppConfig._();

  static const String packageName = 'com.roidnet.nclexrn';
  static const String packageSuffix = 'nclexrn';
  static const String appNameEn = 'NCLEX-RN Prep';
  static const String appNameAr = 'تحضير NCLEX-RN';
  static const String storeTitle = 'NCLEX RN Rounds: 728 Qs';
  static const String developerName = 'RoidNet';
  static const bool isReligiousApp = false;
  static const String feedbackCollection = 'feedback';

  /// Distinct clinical identity: clean white, medical teal-green and a
  /// warm coral pulse. Patient rounds, soft very-rounded cards, ECG motif.
  static const Color seed = Color(0xFF0E7C7B);
  static const Color deep = Color(0xFF075E63);
  static const Color accent = Color(0xFFFF7A66);
  static const Color warm = Color(0xFFFF7A66);
  static const Color mint = Color(0xFFE9F7F5);
  static const Color ink = Color(0xFF123B3C);
  static const String defaultLocale = 'en';

  // Monetization: 35% free per topic, capped at 100 open questions per
  // topic. A rewarded ad unlocks 10 more questions in one topic.
  // Fail-closed: no RevenueCat key / failure / offline keeps paid content
  // locked and the free tier open; a cached Pro entitlement still unlocks.
  static const double freeFractionPerTopic = 0.35;
  static const int freeCapPerTopic = 100;
  static const int rewardedUnlockCount = 10;
  static bool get adsEnabled => AdConfig.isConfigured;
  static const bool iapEnabled = true;

  // Exam shape. The real NCLEX-RN is adaptive (85-150 items, up to 5 hours,
  // no fixed percentage pass mark; NCSBN 2026 test plan). This mock is a
  // fixed practice quiz with an app-defined 70% readiness target.
  static const int examQuestions = 25;
  static const int examMinutes = 40;
  static const num passPercent = 70;
  static const int practiceQuestions = 10;
  static const num readyPercent = passPercent;
  static int examSeconds(int n) => (n * examMinutes * 60 / examQuestions).round();

  // Links (UTM tracked).
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  /// Syrian WhatsApp number, used only inside the chat link. It is never
  /// shown as text in the UI, screenshots or store assets.
  static const String whatsappNumber = '+963933025098';
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appNameAr : appNameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I am coming from ($appName) app and I want to inquire about custom app development services.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }
}
