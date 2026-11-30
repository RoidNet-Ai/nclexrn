/// One multiple-choice question. [expl] holds one explanation per choice.
class Q {
  const Q(this.topic, this.q, this.choices, this.answer, this.expl);
  final String topic;
  final String q;
  final List<String> choices;
  final int answer;
  final List<String> expl;
}

/// One multiple-response question (Next-Gen style "select all that apply").
/// [answers] lists every correct choice index; [expl] holds one explanation
/// per choice.
class Qmr {
  const Qmr(this.topic, this.q, this.choices, this.answers, this.expl, this.teach);
  final String topic;
  final String q;
  final List<String> choices;
  final List<int> answers;
  final List<String> expl;
  final String teach;
}

/// Partial credit for multiple-response items: +1 per correct option picked,
/// -1 per wrong option picked, floored at zero, normalized to 0..1.
/// App-defined take on the +/- scoring rule NCSBN describes for NGN items:
/// https://www.ncsbn.org/resources.page (Item Scoring, 2023).
double mrScore(Set<int> picked, List<int> answers) {
  final correct = answers.toSet();
  final hits = picked.intersection(correct).length;
  final wrong = picked.difference(correct).length;
  final raw = hits - wrong;
  if (raw <= 0) return 0;
  return raw / correct.length;
}
