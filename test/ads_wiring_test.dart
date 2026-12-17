import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nclexrn/core/ads/ad_config.dart';

void main() {
  test('ads stay off without injected unit ids (fail-closed)', () {
    // No --dart-define in tests: nothing may fall back to another app.
    expect(AdConfig.isConfigured, isFalse);
  });

  test('all five formats are wired with a MediaView native factory', () {
    String read(String p) => File(p).readAsStringSync();
    expect(read('lib/core/ads/banner_ad_bar.dart').contains('BannerAd'), isTrue);
    expect(read('lib/core/ads/fullscreen_ads.dart').contains('InterstitialAd'), isTrue);
    expect(read('lib/core/ads/fullscreen_ads.dart').contains('AppOpenAd'), isTrue);
    expect(read('lib/core/ads/rewarded_ad.dart').contains('RewardedAd'), isTrue);
    expect(read('lib/core/ads/native_ad_tile.dart').contains("factoryId: 'listTile'"), isTrue);
    final kt = read('android/app/src/main/kotlin/com/roidnet/nclexrn/ListTileNativeAdFactory.kt');
    expect(kt.contains('MediaView'), isTrue);
    expect(kt.contains('mediaContent'), isTrue);
    final swift = read('ios/Runner/AppDelegate.swift');
    expect(swift.contains('MediaView'), isTrue);
    expect(swift.contains('mediaContent'), isTrue);
    // Banner above slim bar, collapses when unfilled.
    expect(read('lib/core/ads/banner_ad_bar.dart').contains('SizedBox.shrink'), isTrue);
    expect(read('lib/features/home/home_page.dart').contains('BannerAdBar'), isTrue);
  });

  test('proguard keeps WorkManager/Room for R8 release', () {
    final rules = File('android/app/proguard-rules.pro').readAsStringSync();
    expect(rules.contains('androidx.work'), isTrue);
    expect(rules.contains('RoomDatabase'), isTrue);
  });
}
