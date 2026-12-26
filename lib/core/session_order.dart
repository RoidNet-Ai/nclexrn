/// The order a quiz session shows its questions in.
///
/// The answer slot of a question is a function of its bank id
/// (`laidOut(id)`), which is uniform across the bank but would be readable
/// off the screen if a session ever showed the questions in bank order: the
/// question number would name the slot. Every entry point therefore builds
/// its session through [sessionOrder], and a test asserts that each one does.
library;

import 'dart:math';

/// A shuffled copy of [ids], so a session never runs in bank order.
List<int> sessionOrder(List<int> ids, {Random? random}) =>
    [...ids]..shuffle(random ?? Random());
