import 'package:flutter_test/flutter_test.dart';
import 'package:nclexrn/core/answer_layout.dart';
import 'package:nclexrn/core/questions.dart';

void main() {
  for (final entry in {for (final l in kLocales) 'bank_$l': bankFor(l)}.entries) {
    final name = entry.key;
    final bank = entry.value;
    test('$name: layout keeps correct choice and explanation pairing', () {
      pinLaunchSeed(7);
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
      pinLaunchSeed(11);
      for (var k = 0; k < bank.length; k++) {
        final laid = bank[k].laidOut(k);
        counts[laid.answer] = (counts[laid.answer] ?? 0) + 1;
      }
      final total = bank.length;
      for (var slot = 0; slot < 4; slot++) {
        final share = (counts[slot] ?? 0) / total;
        expect((share - 0.25).abs(), lessThanOrEqualTo(0.02),
            reason: 'slot $slot holds ${(share * 100).toStringAsFixed(1)}%: $counts');
      }
    });

    test('$name: the same question does not keep its slot across launches', () {
      pinLaunchSeed(1);
      final first = [for (var k = 0; k < bank.length; k++) bank[k].laidOut(k).answer];
      pinLaunchSeed(2);
      final second = [for (var k = 0; k < bank.length; k++) bank[k].laidOut(k).answer];
      var same = 0;
      for (var k = 0; k < bank.length; k++) {
        if (first[k] == second[k]) same++;
      }
      expect(same / bank.length, lessThan(0.35),
          reason: '$same of ${bank.length} questions kept the same slot under two '
              'launches, which is a slot a learner can learn across retakes');
    });
  }
}
