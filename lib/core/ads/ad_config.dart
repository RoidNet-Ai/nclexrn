import 'package:flutter/foundation.dart';

/// AdMob identifiers, injected at build time once the owner creates this
/// app's AdMob records (API creation is permission-blocked on the account,
/// verified 2026-12-17). Empty means ads stay off and every placement
/// collapses; nothing falls back to a wrong app's units. A proof build may
/// pass Google's test ids explicitly with --dart-define; a store build must
/// pass the real ids (see docs/store/admob-setup.md).
class AdConfig {
  AdConfig._();

  static const String androidAppId =
      String.fromEnvironment('ADMOB_APP_ID_ANDROID');
  static const String iosAppId = String.fromEnvironment('ADMOB_APP_ID_IOS');
  static const String androidBannerUnitId =
      String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const String iosBannerUnitId =
      String.fromEnvironment('ADMOB_BANNER_IOS');
  static const String androidRewardedUnitId =
      String.fromEnvironment('ADMOB_REWARDED_ANDROID');
  static const String iosRewardedUnitId =
      String.fromEnvironment('ADMOB_REWARDED_IOS');
  static const String androidInterstitialUnitId =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ANDROID');
  static const String iosInterstitialUnitId =
      String.fromEnvironment('ADMOB_INTERSTITIAL_IOS');
  static const String androidAppOpenUnitId =
      String.fromEnvironment('ADMOB_APP_OPEN_ANDROID');
  static const String iosAppOpenUnitId =
      String.fromEnvironment('ADMOB_APP_OPEN_IOS');
  static const String androidNativeUnitId =
      String.fromEnvironment('ADMOB_NATIVE_ANDROID');
  static const String iosNativeUnitId =
      String.fromEnvironment('ADMOB_NATIVE_IOS');

  /// True on iOS when tracking permission was not granted.
  static bool nonPersonalized = false;

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;
  static String get appId => isIos ? iosAppId : androidAppId;
  static String get bannerUnitId =>
      isIos ? iosBannerUnitId : androidBannerUnitId;
  static String get rewardedUnitId =>
      isIos ? iosRewardedUnitId : androidRewardedUnitId;
  static String get interstitialUnitId =>
      isIos ? iosInterstitialUnitId : androidInterstitialUnitId;
  static String get appOpenUnitId =>
      isIos ? iosAppOpenUnitId : androidAppOpenUnitId;
  static String get nativeUnitId =>
      isIos ? iosNativeUnitId : androidNativeUnitId;

  static final RegExp _shape = RegExp(r'^ca-app-pub-\d{16}[~/]\d+$');
  static bool isWellFormed(String id) => _shape.hasMatch(id);

  /// Ads run only when every unit for this platform was injected.
  static bool get isConfigured =>
      isWellFormed(appId) &&
      isWellFormed(bannerUnitId) &&
      isWellFormed(rewardedUnitId) &&
      isWellFormed(interstitialUnitId) &&
      isWellFormed(appOpenUnitId) &&
      isWellFormed(nativeUnitId);
}
