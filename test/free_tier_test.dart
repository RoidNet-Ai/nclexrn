import 'package:flutter_test/flutter_test.dart';
import 'package:nclexrn/core/config/app_config.dart';
import 'package:nclexrn/core/monetization/free_tier.dart';
import 'package:nclexrn/core/questions.dart';

void main() {
  test('free tier is 35% per topic capped at 100', () {
    for (final t in topicKeys) {
      final total = FreeTier.topicTotal(t);
      final expected = (total * 0.35).floor().clamp(1, 100);
      expect(FreeTier.freeCount(t), expected, reason: t);
      expect(FreeTier.freeCount(t), lessThanOrEqualTo(AppConfig.freeCapPerTopic));
    }
    expect(FreeTier.totalQuestions(), bankEn.length + bankMrEn.length);
    expect(FreeTier.totalFree(),
        topicKeys.fold(0, (a, t) => a + FreeTier.freeCount(t)));
  });

  test('free tier includes Next-Gen items in every topic', () {
    for (final t in topicKeys) {
      final open = FreeTier.openItemIds(t, pro: false, rewardedUnlocked: 0);
      expect(open.any((id) => id >= 1000), isTrue, reason: t);
    }
  });

  test('locked items stay locked for non-pro, open for pro and rewarded', () {
    for (final t in topicKeys) {
      final ids = FreeTier.topicItemIds(t);
      final free = FreeTier.freeCount(t);
      expect(FreeTier.isOpen(t, ids[free - 1], pro: false, rewardedUnlocked: 0), isTrue);
      expect(FreeTier.isOpen(t, ids[free], pro: false, rewardedUnlocked: 0), isFalse);
      expect(FreeTier.isOpen(t, ids[free], pro: true, rewardedUnlocked: 0), isTrue);
      expect(
          FreeTier.isOpen(t, ids[free + 9],
              pro: false, rewardedUnlocked: AppConfig.rewardedUnlockCount),
          isTrue);
    }
  });
}
