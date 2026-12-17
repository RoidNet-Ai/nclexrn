import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/native_ad_tile.dart';
import '../../core/ads/rewarded_ad.dart';
import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/monetization/free_tier.dart';
import '../../core/questions.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../quiz/quiz_page.dart';

const _topicIcons = {
  'sf': Icons.shield,
  'ba': Icons.monitor_heart,
  'ph': Icons.medication,
  'pa': Icons.emergency,
  'ex': Icons.school,
};

/// Home shell content: Practice / Mock exam / Mistakes / Progress.
/// The banner and slim bottom bar live in the app shell (app.dart).
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int tab = 0;
  String? topic; // null = all topics

  List<int> _openIds({bool mrOnly = false, bool singleOnly = false, String? onlyTopic}) {
    final pro = ref.read(billingProvider).pro;
    final unlocks = ref.read(rewardedUnlocksProvider);
    final topics = onlyTopic != null ? [onlyTopic] : topic == null ? topicKeys : [topic!];
    final ids = <int>[];
    for (final t in topics) {
      ids.addAll(FreeTier.openItemIds(t,
          pro: pro, rewardedUnlocked: unlocks[t] ?? 0));
    }
    return ids
        .where((id) => (!mrOnly || id >= 1000) && (!singleOnly || id < 1000))
        .toList();
  }

  void _start(List<int> ids, QuizMode mode, {int? take}) {
    if (ids.isEmpty) {
      _showLocked();
      return;
    }
    final shuffled = [...ids]..shuffle(Random());
    final chosen = take == null ? shuffled : shuffled.take(take).toList();
    context.push('/quiz',
        extra: QuizArgs(
            items: [for (final id in chosen) QuizItem(id)], mode: mode));
  }

  /// Tapping a topic card starts its questions at once. It must never
  /// look like a dead tap that only selects a chip off-screen.
  void _startTopic(String t) {
    setState(() => topic = t);
    _start(_openIds(onlyTopic: t), QuizMode.practice,
        take: AppConfig.practiceQuestions);
  }

  void _showLocked() {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.lockedTitle,
                style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l.lockedBody),
            const SizedBox(height: 16),
            if (topic != null)
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _watchRewarded(topic!);
                },
                icon: const Icon(Icons.play_circle),
                label: Text(
                    l.watchAdUnlock(AppConfig.rewardedUnlockCount)),
              ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                Navigator.of(sheetContext).pop();
                context.push('/paywall');
              },
              child: Text(l.seePro),
            ),
            TextButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: Text(l.notNow),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _watchRewarded(String t) async {
    final l = AppLocalizations.of(context);
    final earned = await ref.read(rewardedAdRunnerProvider)();
    if (!mounted) return;
    if (earned) {
      ref
          .read(rewardedUnlocksProvider.notifier)
          .add(t, AppConfig.rewardedUnlockCount);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l.unlockedNow(AppConfig.rewardedUnlockCount))));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.adNotReady)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    ref.watch(progressTickProvider);
    final pages = [_practice(l), _exam(l), _review(l), _progress(l)];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: pages[tab],
      // Banner fully above the slim bottom bar; collapses when unfilled.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdBar(),
          _SlimBottomBar(
            index: tab,
            onSelect: (v) => setState(() => tab = v),
            labels: [l.tabPractice, l.tabExam, l.tabReview, l.tabProgress],
          ),
        ],
      ),
    );
  }

  Widget _practice(AppLocalizations l) {
    final pro = ref.watch(billingProvider).pro;
    final unlocks = ref.watch(rewardedUnlocksProvider);
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              scheme.primaryContainer,
              scheme.secondaryContainer,
            ]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.tagline,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              EcgLine(color: scheme.primary, height: 36),
              const SizedBox(height: 8),
              Text(
                pro
                    ? l.proActive
                    : '${l.freeOfTotal(FreeTier.totalFree(), FreeTier.totalQuestions())} • ${l.proUnlockAll}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(l.chooseTopic, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ChoiceChip(
            label: Text(l.allTopics),
            selected: topic == null,
            onSelected: (_) => setState(() => topic = null),
          ),
          for (final t in topicKeys)
            ChoiceChip(
              label: Text(topicName(l, t)),
              selected: topic == t,
              onSelected: (_) => setState(() => topic = t),
            ),
        ]),
        const SizedBox(height: 16),
        for (final t in topicKeys) ...[
          _TopicCard(
            topic: t,
            pro: pro,
            rewardedUnlocked: unlocks[t] ?? 0,
            onTap: () => _startTopic(t),
            onRewarded: () => _watchRewarded(t),
          ),
          const SizedBox(height: 10),
          if (t == 'ba') ...[
            const NativeAdTile(),
            const SizedBox(height: 10),
          ],
        ],
        FilledButton.icon(
          onPressed: () => _start(_openIds(), QuizMode.practice,
              take: AppConfig.practiceQuestions),
          icon: const Icon(Icons.play_arrow),
          label: Text(l.startPractice),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _start(_openIds(mrOnly: true), QuizMode.practice),
          icon: const Icon(Icons.checklist),
          label: Text('${l.nextGen} • ${l.nextGenNote}'),
        ),
        if (!pro) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/paywall'),
            icon: const Icon(Icons.workspace_premium),
            label: Text(l.seePro),
          ),
        ],
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(l.disclaimer,
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ),
      ],
    );
  }

  Widget _exam(AppLocalizations l) {
    final store = ref.watch(storeProvider);
    final n = min(AppConfig.examQuestions, _openIds().length);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.examTitle, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        EcgLine(color: Theme.of(context).colorScheme.primary, height: 36),
        const SizedBox(height: 12),
        Text(
          l.examIntro(
            n,
            (AppConfig.examSeconds(n) / 60).ceil(),
            AppConfig.passPercent.toInt(),
          ),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (store.examLast != null) ...[
          const SizedBox(height: 8),
          Text(l.lastBest(store.examLast!, store.examBest ?? 0)),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _start(_openIds(), QuizMode.exam, take: n),
          icon: const Icon(Icons.timer),
          label: Text(l.startExam),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.examFactsTitle,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(l.examFacts),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _review(AppLocalizations l) {
    final store = ref.watch(storeProvider);
    // Only open mistakes are reviewable; locked ones stay locked.
    final open = _openIds().toSet();
    final wrong = store.wrong.where(open.contains).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.reviewTitle, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(
          wrong.isEmpty ? l.reviewEmpty : l.reviewCount(wrong.length),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed:
              wrong.isEmpty ? null : () => _start(wrong, QuizMode.review),
          icon: const Icon(Icons.replay),
          label: Text(l.startReview),
        ),
        const SizedBox(height: 28),
        Text(l.flaggedTitle, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Builder(builder: (_) {
          final flagged = store.flagged.where(open.contains).toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(flagged.isEmpty ? l.flaggedEmpty : l.reviewCount(flagged.length),
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: flagged.isEmpty
                  ? null
                  : () => _start(flagged, QuizMode.review),
              icon: const Icon(Icons.flag),
              label: Text(l.startFlagged),
            ),
          ]);
        }),
      ],
    );
  }

  Widget _progress(AppLocalizations l) {
    final store = ref.watch(storeProvider);
    final seenAll = topicKeys.fold<int>(0, (a, t) => a + store.seen(t));
    final okAll = topicKeys.fold<int>(0, (a, t) => a + store.correct(t));
    final overall = seenAll == 0 ? null : (100 * okAll / seenAll).round();
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.readiness, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(l.readyAt(AppConfig.readyPercent.toInt())),
        const SizedBox(height: 12),
        Text(
          l.overallEstimate(overall == null ? l.notStarted : '$overall%'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        for (final t in topicKeys) ...[
          Builder(builder: (_) {
            final r = store.readiness(t);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    '${topicName(l, t)}: ${r == null ? l.notStarted : '$r%'}'),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: (r ?? 0) / 100,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(8),
                  color: (r ?? 0) >= AppConfig.readyPercent
                      ? scheme.primary
                      : scheme.secondary,
                ),
                const SizedBox(height: 16),
              ],
            );
          }),
        ],
        FilledButton.icon(
          onPressed: () {
            var weakest = topicKeys.first;
            var lowest = 101;
            for (final t in topicKeys) {
              final r = store.readiness(t) ?? 0;
              if (r < lowest) { lowest = r; weakest = t; }
            }
            _startTopic(weakest);
          },
          icon: const Icon(Icons.fitness_center),
          label: Text(l.weakDrill),
        ),
        const SizedBox(height: 16),
        Text(l.readinessNote,
            style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.pro,
    required this.rewardedUnlocked,
    required this.onTap,
    required this.onRewarded,
  });
  final String topic;
  final bool pro;
  final int rewardedUnlocked;
  final VoidCallback onTap;
  final VoidCallback onRewarded;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final total = FreeTier.topicTotal(topic);
    final free = FreeTier.freeCount(topic);
    final open = pro ? total : FreeTier.openCount(topic, rewardedUnlocked);
    final locked = total - open;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              key: ValueKey('topic-card-$topic'),
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(_topicIcons[topic], color: scheme.primary),
              ),
              title: Text(topicName(l, topic),
                  style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text(
                  '${l.tapToStart}\n${l.freeOfTotal(free, total)} • ${l.openCount(open)}${locked > 0 ? ' • ${l.lockedCount(locked)}' : ''}'),
              trailing: Icon(Icons.play_circle_fill,
                  size: 36, color: scheme.primary),
              onTap: onTap,
            ),
            LinearProgressIndicator(
              value: total == 0 ? 0 : open / total,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            // Rewarded entry is visible before the free quota runs out.
            if (!pro && locked > 0) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: onRewarded,
                icon: const Icon(Icons.play_circle_outline),
                label: Text(l.watchAdUnlock(AppConfig.rewardedUnlockCount)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Slim bottom bar (~60dp incl. safe area). The banner sits above it in
/// the app shell and collapses when unfilled.
class _SlimBottomBar extends StatelessWidget {
  const _SlimBottomBar({
    required this.index,
    required this.onSelect,
    required this.labels,
  });
  final int index;
  final ValueChanged<int> onSelect;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const icons = [
      Icons.play_arrow,
      Icons.timer,
      Icons.replay,
      Icons.bar_chart,
    ];
    return Container(
      color: scheme.surface,
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            for (var idx = 0; idx < labels.length; idx++)
              Expanded(
                child: InkWell(
                  onTap: () => onSelect(idx),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icons[idx],
                          size: 24,
                          color: idx == index
                              ? scheme.primary
                              : scheme.onSurfaceVariant),
                      Text(
                        labels[idx],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: idx == index
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: idx == index
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
