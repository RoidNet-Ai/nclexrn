import 'dart:math';

import '../config/app_config.dart';
import '../questions.dart';

/// Free-tier math, per topic (section). The bank order is deterministic:
/// single-answer items first (bank index), then multiple-response items
/// (index + 1000), exactly as the mistake list stores them.
class FreeTier {
  FreeTier._();

  /// All item ids of a topic, single-answer and Next-Gen interleaved in
  /// proportion, so the free 35% includes Next-Gen items too (they sit at
  /// the end of the bank and would otherwise all be locked).
  static List<int> topicItemIds(String topic) {
    final single = [
      for (var i = 0; i < bankEn.length; i++)
        if (bankEn[i].topic == topic) i,
    ];
    final mr = [
      for (var i = 0; i < bankMrEn.length; i++)
        if (bankMrEn[i].topic == topic) 1000 + i,
    ];
    final out = <int>[];
    var a = 0, b = 0;
    while (a < single.length || b < mr.length) {
      final takeMr = b < mr.length &&
          (a >= single.length ||
              (b + 1) / (mr.length + 1) <= (a + 1) / (single.length + 1));
      out.add(takeMr ? mr[b++] : single[a++]);
    }
    return out;
  }

  static int topicTotal(String topic) => topicItemIds(topic).length;

  /// 35% of the topic, capped at 100, at least 1 when the topic has items.
  static int freeCount(String topic) {
    final total = topicTotal(topic);
    if (total == 0) return 0;
    final byFraction = (total * AppConfig.freeFractionPerTopic).floor();
    return max(1, min(byFraction, AppConfig.freeCapPerTopic));
  }

  /// Open count for a non-Pro user: free + rewarded unlocks, never above
  /// the topic size.
  static int openCount(String topic, int rewardedUnlocked) =>
      min(topicTotal(topic), freeCount(topic) + max(0, rewardedUnlocked));

  static bool isOpen(String topic, int itemId,
      {required bool pro, required int rewardedUnlocked}) {
    if (pro) return true;
    final ids = topicItemIds(topic);
    final pos = ids.indexOf(itemId);
    if (pos < 0) return false;
    return pos < openCount(topic, rewardedUnlocked);
  }

  /// Open item ids of a topic for this user.
  static List<int> openItemIds(String topic,
      {required bool pro, required int rewardedUnlocked}) {
    final ids = topicItemIds(topic);
    if (pro) return ids;
    return ids.take(openCount(topic, rewardedUnlocked)).toList();
  }

  static int totalQuestions() =>
      topicKeys.fold(0, (a, t) => a + topicTotal(t));
  static int totalFree() => topicKeys.fold(0, (a, t) => a + freeCount(t));
}
