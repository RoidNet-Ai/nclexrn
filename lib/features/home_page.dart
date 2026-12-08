import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/config.dart';
import '../core/questions.dart';
import '../core/store.dart';
import '../core/strings.dart';
import 'quiz_page.dart';

import 'settings/settings_page.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final Store store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String locale = AppConfig.defaultLocale;
  int tab = 0;
  String? topic; // null = all topics

  S get s => S(locale);
  bool get rtl => locale == 'ar';
  List<Q> get bank => bankFor(locale);
  List<Qmr> get mrBank => mrBankFor(locale);

  List<Item> _items(Iterable<int> idx) => [for (final i in idx) Item(i, bank[i])];
  List<Item> _mrItems(Iterable<int> idx) =>
      [for (final i in idx) Item.multi(i, mrBank[i])];

  List<int> _mrPool() => [
        for (var i = 0; i < mrBank.length; i++)
          if (topic == null || mrBank[i].topic == topic) i,
      ]..shuffle();

  Future<void> _open(List<Item> items, QuizMode mode) async {
    if (items.isEmpty) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) =>
          QuizPage(s: s, store: widget.store, items: items, mode: mode),
    ));
    if (mounted) setState(() {});
  }

  List<int> _pool() => [
        for (var i = 0; i < bank.length; i++)
          if (topic == null || bank[i].topic == topic) i,
      ]..shuffle();

  @override
  Widget build(BuildContext context) {
    final pages = [_practice(), _exam(), _review(), _progress()];
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(s.t('app_name')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RoidnetSettingsPage())),
          ),
        ],
      ),
        body: pages[tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: [
            NavigationDestination(
                icon: const Icon(Icons.play_arrow), label: s.t('tab_practice')),
            NavigationDestination(
                icon: const Icon(Icons.timer), label: s.t('tab_exam')),
            NavigationDestination(
                icon: const Icon(Icons.replay), label: s.t('tab_review')),
            NavigationDestination(
                icon: const Icon(Icons.bar_chart), label: s.t('tab_progress')),
          ],
        ),
      ),
    );
  }

  Widget _practice() {
    final topics = topicKeys;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.t('tagline'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Text(s.t('language'), style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            for (final l in kLocales)
              ButtonSegment(value: l, label: Text(localeNames[l]!)),
          ],
          selected: {locale},
          onSelectionChanged: (v) => setState(() => locale = v.first),
        ),
        const SizedBox(height: 16),
        Text(s.t('subject'), style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ChoiceChip(
            label: Text(s.t('all')),
            selected: topic == null,
            onSelected: (_) => setState(() => topic = null),
          ),
          for (final t in topics)
            ChoiceChip(
              label: Text(s.t('t_$t')),
              selected: topic == t,
              onSelected: (_) => setState(() => topic = t),
            ),
        ]),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => _open(
              _items(_pool().take(AppConfig.practiceQuestions)),
              QuizMode.practice),
          icon: const Icon(Icons.play_arrow),
          label: Text(s.t('start')),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _open(_mrItems(_mrPool()), QuizMode.practice),
          icon: const Icon(Icons.checklist),
          label: Text(s.t('nextgen')),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(s.t('disclaimer'),
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ),
      ],
    );
  }

  Widget _exam() {
    final n = min(AppConfig.examQuestions, bank.length + mrBank.length);
    final last = widget.store.examLast;
    final best = widget.store.examBest;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.t('exam_title'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('$n ${s.t('questions_count')} - ${(AppConfig.examSeconds(n) / 60).ceil()} ${s.t('minutes')}'),
        Text('${s.t('pass_rule')} ${AppConfig.passPercent}%'),
        if (last != null) Text('${s.t('last')}: $last%   ${s.t('best')}: $best%'),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => _open(
              ([..._items(_pool()), ..._mrItems(_mrPool())]..shuffle())
                  .take(n)
                  .toList(),
              QuizMode.exam),
          icon: const Icon(Icons.timer),
          label: Text(s.t('start_exam')),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.t('exam_facts_title'),
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(s.t('exam_facts'),
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _review() {
    final wrong = widget.store.wrong.where((i) => i < bank.length).toList();
    final wrongMr = widget.store.wrong
        .where((i) => i >= 1000 && i - 1000 < mrBank.length)
        .map((i) => i - 1000)
        .toList();
    final total = wrong.length + wrongMr.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.t('review_title'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(total == 0
            ? s.t('review_empty')
            : '$total ${s.t('questions_count')}'),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: total == 0
              ? null
              : () => _open(
                  ([..._items(wrong..shuffle()), ..._mrItems(wrongMr..shuffle())]
                    ..shuffle()),
                  QuizMode.review),
          icon: const Icon(Icons.replay),
          label: Text(s.t('start_review')),
        ),
      ],
    );
  }

  Widget _progress() {
    final theme = Theme.of(context);
    final seenAll = topicKeys.fold<int>(0, (a, t) => a + widget.store.seen(t));
    final okAll =
        topicKeys.fold<int>(0, (a, t) => a + widget.store.correct(t));
    final overall = seenAll == 0 ? null : (100 * okAll / seenAll).round();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.t('readiness'), style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('${s.t('ready_at')} ${AppConfig.readyPercent}%',
            style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),
        Text(
            '${s.t('readiness_overall')}: ${overall == null ? s.t('not_started') : '$overall%'}',
            style: theme.textTheme.titleMedium),
        const SizedBox(height: 16),
        for (final t in topicKeys) ...[
          Builder(builder: (_) {
            final r = widget.store.readiness(t);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${s.t('t_$t')}: ${r == null ? s.t('not_started') : '$r%'}'),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: (r ?? 0) / 100,
                  minHeight: 10,
                  color: (r ?? 0) >= AppConfig.readyPercent
                      ? Colors.green
                      : theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
              ],
            );
          }),
        ],
        Text(s.t('readiness_note'), style: theme.textTheme.bodySmall),
      ],
    );
  }
}
