import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/config.dart';
import '../core/answer_layout.dart';
import '../core/questions.dart';
import '../core/store.dart';
import '../core/strings.dart';

enum QuizMode { practice, exam, review }

/// A question paired with its locale-independent bank index. Either a
/// single-answer [q] or a multiple-response [mr] item.
class Item {
  const Item(this.index, this.q) : mr = null;
  const Item.multi(this.index, this.mr) : q = null;
  final int index;
  final Q? q;
  final Qmr? mr;
  bool get isMr => mr != null;
  String get topic => q?.topic ?? mr!.topic;
}

class QuizPage extends StatefulWidget {
  const QuizPage({
    super.key,
    required this.s,
    required this.store,
    required this.items,
    required this.mode,
  });
  final S s;
  final Store store;
  final List<Item> items;
  final QuizMode mode;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int i = 0;
  double points = 0;
  int? picked;
  final sel = <int>{};
  bool submitted = false;
  final domain = <String, List<double>>{};
  Timer? _timer;
  late int secondsLeft = AppConfig.examSeconds(widget.items.length);

  bool get isExam => widget.mode == QuizMode.exam;
  bool get rtl => widget.s.code == 'ar';

  @override
  void initState() {
    super.initState();
    if (isExam) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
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
    setState(() => i = widget.items.length);
  }

  void _credit(String topic, double got) {
    points += got;
    (domain[topic] ??= [0, 0])[0] += got;
    domain[topic]![1] += 1;
  }

  Future<void> _pick(Item it, int c) async {
    final q = it.q!;
    final ok = c == q.laidOut(it.index).answer;
    await widget.store.record(q.topic, it.index, ok);
    if (!mounted) return;
    setState(() {
      picked = c;
      _credit(q.topic, ok ? 1 : 0);
    });
  }

  Future<void> _submitMr(Item it) async {
    final mr = it.mr!;
    final score = mrScore(sel, mr.answers);
    // MR items use their own index space (+1000) in the mistake list.
    await widget.store.record(mr.topic, 1000 + it.index, score >= 1.0);
    if (!mounted) return;
    setState(() {
      submitted = true;
      _credit(mr.topic, score);
    });
  }

  void _next() {
    setState(() {
      i++;
      picked = null;
      sel.clear();
      submitted = false;
    });
    if (i >= widget.items.length) _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: i >= items.length ? _result() : _question(items[i]),
    );
  }

  String _clock() {
    final m = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _teachCard(String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text('${widget.s.t('teach_point')}: $text'),
      ),
    );
  }

  Widget _question(Item it) {
    final s = widget.s;
    final title = '${i + 1}/${widget.items.length}';
    final body = it.isMr ? _mrBody(it) : _mcqBody(it);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (isExam)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_clock(),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            Chip(label: Text(s.t('t_${it.topic}'))),
            if (it.isMr) ...[
              const SizedBox(width: 8),
              Chip(label: Text(s.t('mr_instruction'))),
            ],
          ]),
          const SizedBox(height: 8),
          ...body,
        ],
      ),
    );
  }

  List<Widget> _mcqBody(Item it) {
    final s = widget.s;
    final q = it.q!.laidOut(it.index);
    final done = picked != null;
    return [
      Text(q.q, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      for (var c = 0; c < q.choices.length; c++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _choice(it, q, c),
        ),
      if (done) ...[
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(q.expl[picked!]),
          ),
        ),
        if (picked != q.answer)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text('${s.t('correct_is')} ${q.choices[q.answer]}. '
                  '${q.expl[q.answer]}'),
            ),
          ),
        _teachCard(teachOf(s.code, it.index)),
        const SizedBox(height: 8),
        FilledButton(onPressed: _next, child: Text(s.t('next'))),
      ],
    ];
  }

  Widget _choice(Item it, Q q, int c) {
    final done = picked != null;
    final isRight = c == q.answer;
    final isPicked = c == picked;
    Color? bg;
    if (done && isRight) bg = Colors.green.withValues(alpha: 0.25);
    if (done && isPicked && !isRight) bg = Colors.red.withValues(alpha: 0.25);
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: bg,
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.all(14),
      ),
      onPressed: done ? null : () => _pick(it, c),
      child: Text(q.choices[c]),
    );
  }

  List<Widget> _mrBody(Item it) {
    final s = widget.s;
    final mr = it.mr!;
    final correct = mr.answers.toSet();
    return [
      Text(mr.q, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      for (var c = 0; c < mr.choices.length; c++)
        _mrChoice(mr, c, correct),
      if (!submitted)
        FilledButton(
          onPressed: sel.isEmpty ? null : () => _submitMr(it),
          child: Text(s.t('submit')),
        ),
      if (submitted) ...[
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(s.t('mr_note')),
          ),
        ),
        for (var c = 0; c < mr.choices.length; c++)
          if (correct.contains(c) || sel.contains(c))
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('${mr.choices[c]} - ${mr.expl[c]}'),
              ),
            ),
        _teachCard(mr.teach),
        const SizedBox(height: 8),
        FilledButton(onPressed: _next, child: Text(s.t('next'))),
      ],
    ];
  }

  Widget _mrChoice(Qmr mr, int c, Set<int> correct) {
    final isRight = correct.contains(c);
    final isPicked = sel.contains(c);
    Color? bg;
    if (submitted && isRight) bg = Colors.green.withValues(alpha: 0.25);
    if (submitted && isPicked && !isRight) {
      bg = Colors.red.withValues(alpha: 0.25);
    }
    return Container(
      color: bg,
      child: CheckboxListTile(
        value: isPicked,
        onChanged: submitted
            ? null
            : (v) => setState(() {
                  v == true ? sel.add(c) : sel.remove(c);
                }),
        title: Text(mr.choices[c]),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  Widget _result() {
    final s = widget.s;
    final total = widget.items.length;
    final pct = (100 * points / total).round();
    final passed = 100 * points / total >= AppConfig.passPercent;
    if (isExam) widget.store.saveExam(pct);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('result_title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Text('$pct%',
                style:
                    const TextStyle(fontSize: 64, fontWeight: FontWeight.bold)),
          ),
          Center(
              child:
                  Text('${_fmt(points)} / $total ${s.t('questions_count')}')),
          if (isExam) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                passed ? s.t('passed') : s.t('failed'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Center(child: Text('${s.t('pass_rule')} ${AppConfig.passPercent}%')),
          ],
          if (widget.items.any((it) => it.isMr)) ...[
            const SizedBox(height: 8),
            Text(s.t('mr_note'), style: Theme.of(context).textTheme.bodySmall),
          ],
          if (domain.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(s.t('domain_report'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final e in domain.entries)
              Text('${s.t('t_${e.key}')}: '
                  '${(100 * e.value[0] / e.value[1]).round()}%'),
          ],
          const SizedBox(height: 24),
          Center(
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.t('restart')),
            ),
          ),
        ],
      ),
    );
  }
}
