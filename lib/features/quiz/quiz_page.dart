import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/answer_layout.dart';
import '../../core/config/app_config.dart';
import '../../core/questions.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';

enum QuizMode { practice, exam, review }

/// One item: bank index for single-answer, index + 1000 for Next-Gen.
class QuizItem {
  const QuizItem(this.id);
  final int id;
  bool get isMr => id >= 1000;
  String get topic => isMr ? bankMrEn[id - 1000].topic : bankEn[id].topic;
}

class QuizArgs {
  const QuizArgs({required this.items, required this.mode});
  final List<QuizItem> items;
  final QuizMode mode;
}

String topicName(AppLocalizations l, String topic) => switch (topic) {
      'sf' => l.topicSf,
      'ba' => l.topicBa,
      'ph' => l.topicPh,
      'pa' => l.topicPa,
      _ => l.topicEx,
    };

class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key, required this.args});
  final QuizArgs args;
  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  int i = 0;
  double points = 0;
  int? picked;
  final sel = <int>{};
  bool submitted = false;
  final domain = <String, List<double>>{};
  final outcomes = <({QuizItem item, double score, String pickedText, String correctText, String teach})>[];
  Timer? _timer;
  late int secondsLeft = AppConfig.examSeconds(widget.args.items.length);

  bool get isExam => widget.args.mode == QuizMode.exam;
  bool get finished => i >= widget.args.items.length;

  @override
  void initState() {
    super.initState();
    if (isExam) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        if (secondsLeft <= 1) {
          _finish();
        } else {
          setState(() => secondsLeft--);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _finish() {
    _timer?.cancel();
    if (!mounted) return;
    setState(() => i = widget.args.items.length);
    _saveResult();
  }

  bool _saved = false;
  void _saveResult() {
    if (_saved || widget.args.items.isEmpty) return;
    _saved = true;
    final pct = (100 * points / widget.args.items.length).round();
    if (isExam) ref.read(storeProvider).saveExam(pct);
    ref.read(progressTickProvider.notifier).bump();
  }

  void _credit(String topic, double got) {
    points += got;
    (domain[topic] ??= [0, 0])[0] += got;
    domain[topic]![1] += 1;
  }

  void _pick(QuizItem it, Q q, int c) {
    if (picked != null) return;
    final ok = c == q.answer;
    // Instant feedback first: a tap must never wait on storage.
    setState(() {
      picked = c;
      _credit(q.topic, ok ? 1 : 0);
      outcomes.add((item: it, score: ok ? 1 : 0,
          pickedText: q.choices[c], correctText: q.choices[q.answer],
          teach: (Localizations.localeOf(context).languageCode == 'ar'
              ? teachAr : teachEn)[it.id]));
    });
    unawaited(ref.read(storeProvider).record(q.topic, it.id, ok)
        .catchError((_) {}));
  }

  void _submitMr(QuizItem it, Qmr mr) {
    if (submitted || sel.isEmpty) return;
    final score = mrScore(sel, mr.answers);
    setState(() {
      submitted = true;
      _credit(mr.topic, score);
      outcomes.add((item: it, score: score,
          pickedText: [for (final c in sel) mr.choices[c]].join(' • '),
          correctText: [for (final c in mr.answers) mr.choices[c]].join(' • '),
          teach: mr.teach));
    });
    unawaited(ref.read(storeProvider)
        .record(mr.topic, it.id, score >= 1.0).catchError((_) {}));
  }

  void _next() {
    setState(() {
      i++;
      picked = null;
      sel.clear();
      submitted = false;
    });
    if (finished) {
      _timer?.cancel();
      _saveResult();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    if (finished) return _results(context, l);
    final it = widget.args.items[i];
    final answered = it.isMr ? submitted : picked != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.questionOf(i + 1, widget.args.items.length)),
        actions: [
          IconButton(
            key: const ValueKey('flag-question'),
            tooltip: l.flagQuestion,
            icon: Icon(ref.watch(storeProvider).flagged.contains(it.id)
                ? Icons.flag : Icons.flag_outlined),
            onPressed: () async {
              await ref.read(storeProvider).toggleFlagged(it.id);
              if (mounted) setState(() {});
            },
          ),
          if (isExam)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Center(
                child: Text(
                  l.timeLeft(
                    '${secondsLeft ~/ 60}',
                    (secondsLeft % 60).toString().padLeft(2, '0'),
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (i + (answered ? 1 : 0)) / widget.args.items.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 16),
          if (it.isMr)
            _mrBody(context, l, locale, it)
          else
            _qBody(context, l, locale, it),
          const SizedBox(height: 20),
          if (answered)
            FilledButton(
              onPressed: _next,
              child: Text(
                  i + 1 >= widget.args.items.length ? l.done : l.next),
            ),
        ],
      ),
    );
  }

  Widget _qBody(BuildContext context, AppLocalizations l, String locale,
      QuizItem it) {
    final q = bankFor(locale)[it.id].laidOut(it.id);
    final teach = (locale == 'ar' ? teachAr : teachEn)[it.id];
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chip(label: Text(topicName(l, q.topic))),
        const SizedBox(height: 12),
        Text(q.q, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        for (var c = 0; c < q.choices.length; c++) ...[
          Card(
            color: picked == null
                ? null
                : c == q.answer
                    ? scheme.primaryContainer
                    : c == picked
                        ? scheme.secondaryContainer
                        : null,
            // The whole answer card is one large tap target, so a tap
            // anywhere on the question answers at once.
            child: InkWell(
              key: ValueKey('choice-$c'),
              borderRadius: BorderRadius.circular(32),
              onTap: picked == null ? () => _pick(it, q, c) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                child: Row(children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: picked != null && c == q.answer
                        ? scheme.primary
                        : scheme.primaryContainer,
                    foregroundColor: picked != null && c == q.answer
                        ? scheme.onPrimary
                        : scheme.onPrimaryContainer,
                    child: Text('${c + 1}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(q.choices[c],
                        style: Theme.of(context).textTheme.bodyLarge),
                  ),
                  if (picked != null)
                    Icon(
                      c == q.answer
                          ? Icons.check_circle
                          : c == picked
                              ? Icons.cancel
                              : Icons.circle_outlined,
                      color: c == q.answer
                          ? scheme.primary
                          : c == picked
                              ? scheme.secondary
                              : scheme.outlineVariant,
                    ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (picked != null) ...[
          const SizedBox(height: 8),
          Text(l.whyTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var c = 0; c < q.choices.length; c++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('${c + 1}. ${q.expl[c]}'),
            ),
          const SizedBox(height: 8),
          Card(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text('${l.teachPoint}: $teach'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _mrBody(BuildContext context, AppLocalizations l, String locale,
      QuizItem it) {
    final mr = mrBankFor(locale)[it.id - 1000];
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(spacing: 8, children: [
          Chip(label: Text(topicName(l, mr.topic))),
          Chip(
            avatar: const Icon(Icons.checklist, size: 18),
            label: Text(l.nextGen),
          ),
        ]),
        const SizedBox(height: 12),
        Text(mr.q, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(l.selectAll, style: Theme.of(context).textTheme.titleMedium),
        Text(l.mrNote, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        for (var c = 0; c < mr.choices.length; c++) ...[
          Card(
            color: !submitted
                ? null
                : mr.answers.contains(c)
                    ? scheme.primaryContainer
                    : sel.contains(c)
                        ? scheme.errorContainer
                        : null,
            child: InkWell(
              key: ValueKey('mr-choice-$c'),
              borderRadius: BorderRadius.circular(32),
              onTap: submitted
                  ? null
                  : () => setState(() => sel.contains(c)
                      ? sel.remove(c)
                      : sel.add(c)),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(children: [
                  Checkbox(
                    value: sel.contains(c),
                    onChanged: submitted
                        ? null
                        : (v) => setState(() =>
                            v == true ? sel.add(c) : sel.remove(c)),
                  ),
                  Expanded(
                    child: Text(mr.choices[c],
                        style: Theme.of(context).textTheme.bodyLarge),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (!submitted)
          FilledButton(
            onPressed: sel.isEmpty ? null : () => _submitMr(it, mr),
            child: Text(l.submit),
          ),
        if (submitted) ...[
          const SizedBox(height: 8),
          Text(l.whyTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var c = 0; c < mr.choices.length; c++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('${c + 1}. ${mr.expl[c]}'),
            ),
          const SizedBox(height: 8),
          Card(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text('${l.teachPoint}: ${mr.teach}'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _results(BuildContext context, AppLocalizations l) {
    final total = widget.args.items.length;
    final pct = total == 0 ? 0 : (100 * points / total).round();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.yourScore)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          EcgLine(color: scheme.primary),
          const SizedBox(height: 16),
          Center(
            child: Text('$pct%',
                style: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ),
          Center(
            child: Text(
              pct >= AppConfig.passPercent ? l.passed : l.notPassed,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: pct >= AppConfig.passPercent
                      ? scheme.primary
                      : scheme.error),
            ),
          ),
          const SizedBox(height: 24),
          Text(l.scoreByTopic,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final t in topicKeys)
            if (domain[t] != null)
              ListTile(
                title: Text(topicName(l, t)),
                trailing: Text(
                    '${(100 * domain[t]![0] / domain[t]![1]).round()}%'),
              ),
          const SizedBox(height: 24),
          Text(l.reviewAnswers,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var n = 0; n < outcomes.length; n++)
            Card(child: ExpansionTile(
              leading: Icon(
                  outcomes[n].score >= 1 ? Icons.check_circle : Icons.cancel,
                  color: outcomes[n].score >= 1 ? scheme.primary : scheme.error),
              title: Text('${n + 1}. ${outcomes[n].score >= 1 ? l.correctMark : l.wrongMark}'),
              children: [
                ListTile(title: Text('${l.yourAnswer}: ${outcomes[n].pickedText}')),
                ListTile(title: Text('${l.correctAnswer} ${outcomes[n].correctText}')),
                ListTile(title: Text('${l.teachPoint}: ${outcomes[n].teach}')),
              ],
            )),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              // Natural break: leaving results may show an interstitial.
              FullScreenAds.maybeShowInterstitial();
              context.go('/');
            },
            child: Text(l.backHome),
          ),
        ],
      ),
    );
  }
}
