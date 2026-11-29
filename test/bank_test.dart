import 'package:nclexrn/core/config.dart';
import 'package:nclexrn/core/questions.dart';
import 'package:nclexrn/core/strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('banks are index-aligned across locales', () {
    final base = bankFor(kLocales.first);
    for (final l in kLocales) {
      final b = bankFor(l);
      expect(b.length, base.length, reason: l);
      for (var i = 0; i < b.length; i++) {
        expect(b[i].topic, base[i].topic, reason: '$l #$i');
        expect(b[i].answer, base[i].answer, reason: '$l #$i');
      }
    }
  });

  test('every topic has strings and questions', () {
    for (final l in kLocales) {
      for (final t in topicKeys) {
        expect(S(l).t('t_$t'), isNot('t_$t'), reason: '$l $t');
        expect(bankFor(l).where((q) => q.topic == t), isNotEmpty);
      }
    }
  });

  test('exam rule is consistent', () {
    expect(AppConfig.passPercent, inInclusiveRange(1, 100));
    expect(AppConfig.examQuestions, greaterThan(0));
  });

  test('every string key exists in every locale without EN fallback', () {
    final all = <String>{for (final l in kLocales) ...S.table(l).keys};
    for (final l in kLocales) {
      final own = S.table(l);
      for (final k in all) {
        expect(own.containsKey(k), isTrue, reason: 'locale $l is missing "$k"');
        expect(own[k]!.trim(), isNotEmpty, reason: '$l $k is empty');
      }
    }
  });

  test('correct choice is not systematically the longest', () {
    for (final l in kLocales) {
      final bank = bankFor(l);
      var longest = 0;
      for (final q in bank) {
        final lens = q.choices.map((c) => c.length).toList();
        final best = lens.reduce((a, b) => a > b ? a : b);
        final unique = lens.where((n) => n == best).length == 1;
        if (unique && q.choices[q.answer].length == best) longest++;
      }
      expect(longest / bank.length, lessThanOrEqualTo(0.45),
          reason: '$l: $longest of ${bank.length} correct answers are the longest option');
    }
  });

  test('no leftover text from other template apps', () {
    const foreign = ['cdl', 'fmcsa', 'dmv', 'servsafe', 'kpss', 'yks', 'usmle', 'naturalization'];
    final names = <String>{};
    for (final l in kLocales) {
      final table = S.table(l);
      names.add(table['app_name']!);
      for (final e in table.entries) {
        final v = e.value.toLowerCase();
        for (final f in foreign) {
          expect(v.contains(f), isFalse, reason: '$l ${e.key} mentions "$f"');
        }
        expect(e.key.startsWith('cat_'), isFalse, reason: '$l has dead key ${e.key}');
      }
    }
    expect(names.length, 1, reason: 'app_name differs between locales: $names');
  });

  test('correct answer slot is spread across A/B/C/D', () {
    for (final l in kLocales) {
      final bank = bankFor(l);
      final counts = List<int>.filled(4, 0);
      for (final q in bank) {
        counts[q.answer]++;
      }
      for (var s = 0; s < 4; s++) {
        expect(counts[s], greaterThanOrEqualTo(bank.length ~/ 4 - 2), reason: '$l slot $s $counts');
        expect(counts[s], lessThanOrEqualTo((bank.length + 3) ~/ 4 + 2), reason: '$l slot $s $counts');
      }
    }
  });

  for (final l in kLocales) {
    test('bank $l is well formed', () {
      for (final q in bankFor(l)) {
        expect(q.choices.length, 4);
        expect(q.expl.length, 4);
        expect(q.answer, inInclusiveRange(0, 3));
        expect(q.expl.every((e) => e.length > 15), isTrue, reason: q.q);
        expect(q.choices.toSet().length, 4, reason: q.q);
      }
    });
  }
}
