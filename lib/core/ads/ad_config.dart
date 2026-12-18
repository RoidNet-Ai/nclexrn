import 'package:flutter/foundation.dart';

/// AdMob identifiers: this app's real records on account
/// pub-1953373847953177, pinned as defaultValue (2026-12-18) so no
/// build depends on CI secrets. A proof build may still override
/// with Google's test ids explicitly via --dart-define
/// (release_proof.yml only); CI/release builds pass no ad defines,
/// so an empty secret can never mask these real ids.
class AdConfig {
  AdConfig._();

  static const String androidAppId = String.fromEnvironment(
      'ADMOB_APP_ID_ANDROID',
      defaultValue: 'ca-app-pub-1953373847953177~7116693095');
  static const String iosAppId = String.fromEnvironment(
      'ADMOB_APP_ID_IOS',
      defaultValue: 'ca-app-pub-1953373847953177~7497159017');
  static const String androidBannerUnitId = String.fromEnvironment(
      'ADMOB_BANNER_ANDROID',
      defaultValue: 'ca-app-pub-1953373847953177/6804546954');
  static const String iosBannerUnitId = String.fromEnvironment(
      'ADMOB_BANNER_IOS',
      defaultValue: 'ca-app-pub-1953373847953177/4870995672');
  static const String androidRewardedUnitId = String.fromEnvironment(
      'ADMOB_REWARDED_ANDROID',
      defaultValue: 'ca-app-pub-1953373847953177/8834291419');
  static const String iosRewardedUnitId = String.fromEnvironment(
      'ADMOB_REWARDED_IOS',
      defaultValue: 'ca-app-pub-1953373847953177/2077311376');
  static const String androidInterstitialUnitId = String.fromEnvironment(
      'ADMOB_INTERSTITIAL_ANDROID',
      defaultValue: 'ca-app-pub-1953373847953177/5803611420');
  static const String iosInterstitialUnitId = String.fromEnvironment(
      'ADMOB_INTERSTITIAL_IOS',
      defaultValue: 'ca-app-pub-1953373847953177/5142458416');
  static const String androidAppOpenUnitId = String.fromEnvironment(
      'ADMOB_APP_OPEN_ANDROID',
      defaultValue: 'ca-app-pub-1953373847953177/9081703421');
  static const String iosAppOpenUnitId = String.fromEnvironment(
      'ADMOB_APP_OPEN_IOS',
      defaultValue: 'ca-app-pub-1953373847953177/7855059695');
  static const String androidNativeUnitId = String.fromEnvironment(
      'ADMOB_NATIVE_ANDROID',
      defaultValue: 'ca-app-pub-1953373847953177/3749485695');
  static const String iosNativeUnitId = String.fromEnvironment(
      'ADMOB_NATIVE_IOS',
      defaultValue: 'ca-app-pub-1953373847953177/8451148033');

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

  /// Ads run only when every unit for this platform is a real id.
  static bool get isConfigured =>
      isWellFormed(appId) &&
      isWellFormed(bannerUnitId) &&
      isWellFormed(rewardedUnitId) &&
      isWellFormed(interstitialUnitId) &&
      isWellFormed(appOpenUnitId) &&
      isWellFormed(nativeUnitId);
}
