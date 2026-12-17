import 'package:nclexrn/core/config/app_config.dart';
import 'package:nclexrn/core/questions.dart';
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

  test('every topic has questions', () {
    for (final l in kLocales) {
      for (final t in topicKeys) {
        expect(bankFor(l).where((q) => q.topic == t), isNotEmpty);
      }
    }
  });

  test('bank size is 728 per language with no duplicate stems', () {
    expect(bankEn.length, 664);
    expect(bankAr.length, 664);
    expect(bankMrEn.length, 64);
    expect(bankMrAr.length, 64);
    expect(bankEn.length + bankMrEn.length, 728);
    final stems = bankEn.map((q) => q.q.trim().toLowerCase()).toList();
    expect(stems.toSet().length, stems.length);
    final mrStems = bankMrEn.map((q) => q.q.trim().toLowerCase()).toList();
    expect(mrStems.toSet().length, mrStems.length);
  });

  test('exam rule is consistent', () {
    expect(AppConfig.passPercent, inInclusiveRange(1, 100));
    expect(AppConfig.examQuestions, greaterThan(0));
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
    const foreign = ['cdl', 'fmcsa', 'dmv', 'servsafe', 'kpss', 'usmle'];
    for (final l in kLocales) {
      for (final q in bankFor(l)) {
        for (final f in foreign) {
          expect(q.q.toLowerCase().contains(f), isFalse, reason: q.q);
        }
      }
    }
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

// R&D batch: teaching points and Next-Gen multiple-response banks.
void mrAndTeachTests() {
  test('teaching points align with the bank in every locale', () {
    expect(teachEn.length, bankEn.length);
    expect(teachAr.length, bankAr.length);
    for (final t in [...teachEn, ...teachAr]) {
      expect(t.trim(), isNotEmpty);
    }
  });

  test('multiple-response banks are index-aligned and well-formed', () {
    expect(bankMrAr.length, bankMrEn.length);
    for (var i = 0; i < bankMrEn.length; i++) {
      final en = bankMrEn[i];
      final ar = bankMrAr[i];
      expect(ar.topic, en.topic, reason: 'mr #$i topic');
      expect(ar.answers, en.answers, reason: 'mr #$i answers');
      expect(ar.choices.length, en.choices.length, reason: 'mr #$i choices');
      for (final b in [en, ar]) {
        expect(b.expl.length, b.choices.length, reason: 'mr #$i expl');
        expect(b.answers.length, greaterThanOrEqualTo(2), reason: 'mr #$i >=2 answers');
        for (final a in b.answers) {
          expect(a, inInclusiveRange(0, b.choices.length - 1), reason: 'mr #$i answer range');
        }
        expect(b.teach.trim(), isNotEmpty, reason: 'mr #$i teach');
        expect(b.choices.every((c) => c.trim().isNotEmpty), isTrue);
      }
    }
  });

  test('mrScore partial credit: +/- floored at zero, normalized', () {
    expect(mrScore({0, 1, 2}, [0, 1, 2]), 1.0);
    expect(mrScore({}, [0, 1, 2]), 0);
    expect(mrScore({3, 4}, [0, 1, 2]), 0);
    expect(mrScore({0, 3}, [0, 1]), 0); // 1 hit, 1 miss -> floor 0
    expect(mrScore({0, 1}, [0, 1, 2]), closeTo(2 / 3, 1e-9));
    expect(mrScore({0, 1, 3}, [0, 1, 2]), closeTo(1 / 3, 1e-9));
  });

  mrAndTeachTests();
}
