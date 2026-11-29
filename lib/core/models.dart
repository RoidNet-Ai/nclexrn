/// One multiple-choice question. [expl] holds one explanation per choice.
class Q {
  const Q(this.topic, this.q, this.choices, this.answer, this.expl);
  final String topic;
  final String q;
  final List<String> choices;
  final int answer;
  final List<String> expl;
}
