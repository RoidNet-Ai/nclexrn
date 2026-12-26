import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nclexrn/core/session_order.dart';

void main() {
  test('sessionOrder keeps every id and only changes the order', () {
    final ids = [for (var i = 0; i < 40; i++) i];
    final out = sessionOrder(ids, random: Random(7));
    expect(out.length, ids.length);
    expect([...out]..sort(), ids);
    expect(ids, [for (var i = 0; i < 40; i++) i],
        reason: 'the caller\'s list must not be shuffled in place');
  });

  test('sessionOrder does not return bank order', () {
    final ids = [for (var i = 0; i < 40; i++) i];
    var same = 0;
    const runs = 50;
    for (var r = 0; r < runs; r++) {
      if (sessionOrder(ids).join(',') == ids.join(',')) same++;
    }
    expect(same, lessThan(3),
        reason: '$same of $runs sessions came back in bank order');
  });

  test('every entry point builds its session through sessionOrder', () {
    // The answer slot is the bank id mod 4 (laidOut(id)), which is uniform
    // across the bank and readable off the screen if a session ever runs in
    // bank order: the question number would name the slot. This asserts that
    // no screen builds a session any other way.
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    // A scan that finds nothing would pass every assertion below.
    expect(files.length, greaterThan(20),
        reason: 'dart files scanned: ${files.length}');

    const home = 'lib/features/home/home_page.dart';
    final constructions = <String>[];
    final itemLists = <String>[];
    for (final f in files) {
      final text = f.readAsStringSync();
      if (RegExp(r'QuizArgs\(\s*items:').hasMatch(text)) {
        constructions.add(f.path);
      }
      if (RegExp(r'QuizItem\(\s*id\s*\)').hasMatch(text)) {
        itemLists.add(f.path);
      }
    }
    expect(constructions, isNotEmpty, reason: 'no session is built anywhere');
    expect(constructions, [home],
        reason: 'a session is built outside the one place that shuffles it');
    expect(itemLists, [home],
        reason: 'a question list is built outside the session builder');

    final source = File(home).readAsStringSync();
    final starts = RegExp(r'_start\(').allMatches(source).length;
    expect(starts, greaterThanOrEqualTo(6),
        reason: 'entry points found: $starts - expected the builder plus '
            'practice, topic, exam, wrong-answer review, flagged review and '
            'multiple-response practice');
    expect(source.contains('sessionOrder(ids)'), isTrue,
        reason: 'the session builder no longer shuffles');
    expect(RegExp(r'\.\.shuffle\(').hasMatch(source), isFalse,
        reason: 'a raw shuffle appeared in the screen; use sessionOrder');
  });
}
