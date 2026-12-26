/// Deterministic answer layout: evens out the correct-answer slot across
/// the bank while keeping the question data untouched. Explanations are
/// permuted together with their choice, and "all of the above"-style
/// choices are locked: they keep their authored slot.
library;

import 'dart:math';

import 'models.dart';

/// The permutation for this launch. A launch draws it once, so the same question
/// can sit in a different slot on a retake; nothing about the slot is a property
/// of the question's position in the bank, which is what a learner could learn.
int _launchSeed = Random().nextInt(1 << 31);

/// Pins the launch seed for a test run. Never called by the app.
void pinLaunchSeed(int seed) => _launchSeed = seed;

/// True for choices that must keep their position, like
/// "All of the above" or "None of the above".
bool isLockedChoice(String text) {
  final s = text.trim().toLowerCase();
  const needles = [
    'all of the above',
    'none of the above',
    'both of the above',
    'todas las anteriores',
    'ninguna de las anteriores',
    'toutes les réponses',
    'aucune des réponses',
    'yukarıdakilerin hepsi',
    'hepsi doğrudur',
    'hiçbiri',
    'alle oben genannten',
    'keine der oben genannten',
    'كل ما سبق',
    'جميع ما سبق',
    'لا شيء مما سبق',
    'todas as anteriores',
    'nenhuma das anteriores',
  ];
  return needles.any(s.contains);
}

extension AnswerLayout on Q {
  /// Returns this question with every unlocked choice permuted, so the correct
  /// choice's slot is a property of this launch and of nothing a learner can
  /// read off the screen. Locked choices keep their authored slot and stay
  /// correct when they are the answer.
  ///
  /// This replaced a swap that moved the answer into `position % choices.length`
  /// and left the other choices in authored order: even across the bank, but a
  /// pattern among the wrong values survived it, and the slot was a function of
  /// the question's position, so a retake showed the same question in the same
  /// place.
  Q laidOut(int position) {
    final n = choices.length;
    if (n < 2 || isLockedChoice(choices[answer])) return this;
    final free = [for (var i = 0; i < n; i++) if (!isLockedChoice(choices[i])) i];
    if (free.length < 2) return this;
    final rnd = Random(_launchSeed ^ (position * 0x9E3779B1));
    final order = [...free]..shuffle(rnd);
    final c = List<String>.of(choices);
    final e = List<String>.of(expl);
    var newAnswer = answer;
    for (var k = 0; k < free.length; k++) {
      c[free[k]] = choices[order[k]];
      e[free[k]] = expl[order[k]];
      if (order[k] == answer) newAnswer = free[k];
    }
    return Q(topic, q, c, newAnswer, e);
  }
}
