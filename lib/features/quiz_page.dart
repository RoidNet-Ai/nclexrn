import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/config.dart';
import '../core/answer_layout.dart';
import '../core/models.dart';
import '../core/store.dart';
import '../core/strings.dart';

enum QuizMode { practice, exam, review }

/// A question paired with its locale-independent bank index.
class Item {
  const Item(this.index, this.q);
  final int index;
  final Q q;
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
  int correct = 0;
  int? picked;
  final answers = <int, int>{};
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

  Future<void> _pick(Item it, int c) async {
    final ok = c == it.q.laidOut(it.index).answer;
    answers[i] = c;
    await widget.store.record(it.q.topic, it.index, ok);
    if (!mounted) return;
    setState(() {
      picked = c;
      if (ok) correct++;
    });
  }

  void _next() {
    setState(() {
      i++;
      picked = null;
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

  Widget _question(Item it) {
    final s = widget.s;
    final q = it.q.laidOut(it.index);
    final title = '${i + 1}/${widget.items.length}';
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
          Chip(label: Text(s.t('t_${q.topic}'))),
          const SizedBox(height: 8),
          Text(q.q, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          for (var c = 0; c < q.choices.length; c++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _choice(it, c),
            ),
          if (picked != null) ...[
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
            const SizedBox(height: 8),
            FilledButton(onPressed: _next, child: Text(s.t('next'))),
          ],
        ],
      ),
    );
  }

  Widget _choice(Item it, int c) {
    final q = it.q.laidOut(it.index);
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

  Widget _result() {
    final s = widget.s;
    final total = widget.items.length;
    final pct = (100 * correct / total).round();
    final passed = 100 * correct / total >= AppConfig.passPercent;
    if (isExam) widget.store.saveExam(pct);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('result_title'))),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$pct%',
                style:
                    const TextStyle(fontSize: 64, fontWeight: FontWeight.bold)),
            Text('$correct / $total ${s.t('questions_count')}'),
            if (isExam) ...[
              const SizedBox(height: 8),
              Text(
                passed ? s.t('passed') : s.t('failed'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text('${s.t('pass_rule')} ${AppConfig.passPercent}%'),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.t('restart')),
            ),
          ],
        ),
      ),
    );
  }
}
