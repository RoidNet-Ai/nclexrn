import 'package:flutter_test/flutter_test.dart';
import 'package:nclexrn/core/answer_layout.dart';
import 'package:nclexrn/core/questions.dart';

void main() {
  for (final entry in {for (final l in kLocales) 'bank_$l': bankFor(l)}.entries) {
    final name = entry.key;
    final bank = entry.value;
    test('$name: layout keeps correct choice and explanation pairing', () {
      for (var k = 0; k < bank.length; k++) {
        final q = bank[k];
        final laid = q.laidOut(k);
        expect(laid.choices[laid.answer], q.choices[q.answer], reason: 'q$k');
        for (var c = 0; c < q.choices.length; c++) {
          final j = laid.choices.indexOf(q.choices[c]);
          expect(j, isNonNegative, reason: 'q$k choice $c missing');
          expect(laid.expl[j], q.expl[c], reason: 'q$k expl for choice $c');
          if (isLockedChoice(q.choices[c])) {
            expect(laid.choices[c], q.choices[c], reason: 'locked q$k');
          }
        }
      }
    });

    test('$name: correct-answer slots are evenly distributed', () {
      final counts = <int, int>{};
      for (var k = 0; k < bank.length; k++) {
        final laid = bank[k].laidOut(k);
        counts[laid.answer] = (counts[laid.answer] ?? 0) + 1;
      }
      final expected = bank.length / 4;
      for (var slot = 0; slot < 4; slot++) {
        final c = counts[slot] ?? 0;
        expect(c, greaterThan(expected * 0.5), reason: 'slot $slot starved: $counts');
        expect(c, lessThan(expected * 1.5 + 2), reason: 'slot $slot overloaded: $counts');
      }
    });
  }
}
