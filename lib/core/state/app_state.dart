import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../store.dart';

/// Overridden in main() with the opened preferences.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override in main'),
);

final storeProvider = Provider<Store>((ref) => Store(ref.watch(prefsProvider)));

/// UI + question-bank language. Persisted; Latin digits in both languages.
class LocaleNotifier extends Notifier<String> {
  static const _key = 'locale';
  @override
  String build() =>
      ref.watch(prefsProvider).getString(_key) ?? AppConfig.defaultLocale;
  void set(String code) {
    ref.read(prefsProvider).setString(_key, code);
    state = code;
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, String>(LocaleNotifier.new);

/// First-run flags: onboarding seen, and the one post-onboarding paywall.
class FirstRunNotifier extends Notifier<({bool onboarded, bool paywallShown})> {
  static const _onboardedKey = 'onboarded';
  static const _paywallKey = 'paywall_shown';
  @override
  ({bool onboarded, bool paywallShown}) build() {
    final p = ref.watch(prefsProvider);
    return (
      onboarded: p.getBool(_onboardedKey) ?? false,
      paywallShown: p.getBool(_paywallKey) ?? false,
    );
  }

  void markOnboarded() {
    ref.read(prefsProvider).setBool(_onboardedKey, true);
    state = (onboarded: true, paywallShown: state.paywallShown);
  }

  void markPaywallShown() {
    ref.read(prefsProvider).setBool(_paywallKey, true);
    state = (onboarded: state.onboarded, paywallShown: true);
  }
}

final firstRunProvider =
    NotifierProvider<FirstRunNotifier, ({bool onboarded, bool paywallShown})>(
        FirstRunNotifier.new);

/// Rewarded-ad unlocks: extra open questions per topic, persisted.
class RewardedUnlocksNotifier extends Notifier<Map<String, int>> {
  static String _key(String topic) => 'rewarded_unlock_$topic';
  @override
  Map<String, int> build() {
    final p = ref.watch(prefsProvider);
    return {
      for (final k in p.getKeys())
        if (k.startsWith('rewarded_unlock_'))
          k.substring('rewarded_unlock_'.length): p.getInt(k) ?? 0,
    };
  }

  int forTopic(String topic) => state[topic] ?? 0;

  void add(String topic, int count) {
    final next = forTopic(topic) + count;
    ref.read(prefsProvider).setInt(_key(topic), next);
    state = {...state, topic: next};
  }
}

final rewardedUnlocksProvider =
    NotifierProvider<RewardedUnlocksNotifier, Map<String, int>>(
        RewardedUnlocksNotifier.new);

/// Bumped after every quiz so progress/review screens re-read the store.
class ProgressTickNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final progressTickProvider =
    NotifierProvider<ProgressTickNotifier, int>(ProgressTickNotifier.new);
