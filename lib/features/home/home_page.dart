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
import '../../core/session_order.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../quiz/quiz_page.dart';

const _topicIcons = {
  'sf': Icons.health_and_safety,
  'ba': Icons.monitor_heart,
  'ph': Icons.medication,
  'pa': Icons.emergency,
  'ex': Icons.assignment_turned_in,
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
    final shuffled = sessionOrder(ids);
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
    final total = FreeTier.totalQuestions();
    final free = FreeTier.totalFree();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // Rounds board: today's shift at a glance, vitals first.
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [AppConfig.deep, AppConfig.seed],
            ),
            borderRadius: BorderRadius.circular(36),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(l.roundsTitle,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: Colors.white)),
                  ),
                  const ClinicalBadge(size: 74),
                ],
              ),
              const SizedBox(height: 4),
              Text(l.roundsSub,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: Colors.white)),
              const SizedBox(height: 10),
              const EcgLine(color: Colors.white, height: 34),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _VitalPill(
                    icon: Icons.favorite,
                    label: '${l.vitalsFree} $free/$total'),
                _VitalPill(
                    icon: Icons.lock_open,
                    label: pro
                        ? l.proActive
                        : '${l.vitalsLocked} ${total - free}'),
              ]),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppConfig.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _start(_openIds(), QuizMode.practice,
                    take: AppConfig.practiceQuestions),
                icon: const Icon(Icons.play_arrow),
                label: Text(l.startPractice),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(l.chooseTopic, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(l.tapToStart, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 14),
        for (var idx = 0; idx < topicKeys.length; idx++) ...[
          _TopicCard(
            room: idx + 1,
            topic: topicKeys[idx],
            pro: pro,
            rewardedUnlocked: unlocks[topicKeys[idx]] ?? 0,
            onTap: () => _startTopic(topicKeys[idx]),
            onRewarded: () => _watchRewarded(topicKeys[idx]),
          ),
          const SizedBox(height: 14),
          if (topicKeys[idx] == 'ba') ...[
            const NativeAdTile(),
            const SizedBox(height: 14),
          ],
        ],
        // Next-Gen case studies get their own coral chart card.
        Card(
          color: scheme.secondaryContainer,
          child: InkWell(
            borderRadius: BorderRadius.circular(32),
            onTap: () => _start(_openIds(mrOnly: true), QuizMode.practice),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                const ClinicalBadge(size: 64, icon: Icons.checklist),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.caseStudyTitle,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(l.nextGenNote),
                    ],
                  ),
                ),
                Icon(Icons.play_circle_fill,
                    size: 40, color: scheme.secondary),
              ]),
            ),
          ),
        ),
        if (!pro) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => context.push('/paywall'),
            icon: const Icon(Icons.workspace_premium),
            label: Text(l.seePro),
          ),
        ],
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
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

class _VitalPill extends StatelessWidget {
  const _VitalPill({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800)),
        ]),
      );
}

/// One patient room. The WHOLE card is one big tap target that starts the
/// round at once; the rewarded button inside keeps its own tap.
class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.room,
    required this.topic,
    required this.pro,
    required this.rewardedUnlocked,
    required this.onTap,
    required this.onRewarded,
  });
  final int room;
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
      child: InkWell(
        key: ValueKey('topic-card-$topic'),
        borderRadius: BorderRadius.circular(32),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(l.roomLabel(room),
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSecondaryContainer)),
                ),
                const Spacer(),
                if (locked > 0)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.lock, size: 18, color: scheme.secondary),
                    const SizedBox(width: 4),
                    Text(l.lockedCount(locked),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
              ]),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClinicalBadge(size: 62, icon: _topicIcons[topic]),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(topicName(l, topic),
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                            '${l.freeOfTotal(free, total)} • ${l.openCount(open)}'),
                      ],
                    ),
                  ),
                  Icon(Icons.play_circle_fill,
                      size: 46, color: scheme.primary),
                ],
              ),
              const SizedBox(height: 14),
              // Vitals bar: how much of this room is open.
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : open / total,
                  minHeight: 10,
                  backgroundColor: scheme.primaryContainer,
                  color: AppConfig.accent,
                ),
              ),
              const SizedBox(height: 12),
              Text(l.startRound,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary)),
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
      Icons.medical_services,
      Icons.timer,
      Icons.replay,
      Icons.monitor_heart,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 3),
                        decoration: BoxDecoration(
                          color: idx == index
                              ? scheme.primaryContainer
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Icon(icons[idx],
                            size: 22,
                            color: idx == index
                                ? scheme.primary
                                : scheme.onSurfaceVariant),
                      ),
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
