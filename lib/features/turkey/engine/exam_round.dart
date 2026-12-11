import 'dart:math';

import 'package:globsi/core/data/country.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';

/// One exam-prep question. With [options] the user picks one; without
/// ([isFind]) they tap a province on the map, and any of [accepted] counts.
class ExamQuestion {
  const new({
    required this.subject,
    required this.prompt,
    this.options = const [],
    this.answerIndex = 0,
    this.highlight = const {},
    this.marker,
    this.accepted = const {},
    this.answerName,
    this.reveal = const {},
  });

  /// Item asked about; asked again in a round only when its topic has too
  /// few items, and then with another kind of question.
  final String subject;
  final LocalizedText prompt;
  final List<LocalizedText> options;
  final int answerIndex;

  /// Provinces shaded while asking (the clue of a map question).
  final Set<String> highlight;

  /// Point circled while asking, or after answering a find question.
  final LatLon? marker;

  /// Provinces that answer a find question.
  final Set<String> accepted;

  /// Name of the right answer (find questions have no options).
  final LocalizedText? answerName;

  /// Provinces shown after answering.
  final Set<String> reveal;

  bool get isFind => options.isEmpty;

  /// Whether the question shows a map before it is answered.
  bool get hasMap => isFind || highlight.isNotEmpty || marker != null;

  LocalizedText get answer => answerName ?? options[answerIndex];
}

/// Builds rounds from [ExamData]. Topics take turns so a mixed round covers
/// all chosen topics; within a topic the question kinds are mixed.
class ExamQuestionGenerator {
  new({required this.data, required this.random});

  static const roundLength = 10;

  final ExamData data;
  final Random random;

  List<ExamQuestion> generateRound(
    Set<String> topicIds, {
    int length = roundLength,
  }) {
    final queues = [
      for (final topic in data.topics)
        if (topicIds.contains(topic.id)) _candidates(topic)..shuffle(random),
      if (topicIds.contains(ExamData.factsId))
        [for (final f in data.facts) () => _fact(f)]..shuffle(random),
    ]..shuffle(random);

    // First each item once; small topics (four climate types) then ask
    // the same items again with other kinds of question.
    final round = <ExamQuestion>[];
    final subjects = <String>{};
    final leftovers = [for (final _ in queues) <ExamQuestion>[]];
    var turn = 0;
    while (round.length < length && queues.any((q) => q.isNotEmpty)) {
      final i = turn++ % queues.length;
      final queue = queues[i];
      while (queue.isNotEmpty) {
        final question = queue.removeLast()();
        if (question == null) continue;
        if (subjects.add(question.subject)) {
          round.add(question);
          break;
        }
        leftovers[i].add(question);
      }
    }
    while (round.length < length && leftovers.any((q) => q.isNotEmpty)) {
      final queue = leftovers[turn++ % leftovers.length];
      if (queue.isNotEmpty) round.add(queue.removeLast());
    }
    return round;
  }

  /// Every question a topic can ask, built lazily.
  List<ExamQuestion? Function()> _candidates(ExamTopic topic) => [
    for (final item in topic.items) ...[
      if (topic.mapPrompt != null &&
          (item.provinces.isNotEmpty || item.point != null))
        () => _map(topic, item),
      if (topic.findPrompt != null && item.provinces.isNotEmpty)
        () => _find(topic, item),
      for (final prop in topic.props)
        if (item.props.containsKey(prop.id)) ...[
          if (_valueKeys(topic, prop).length >= 4)
            () => _prop(topic, item, prop),
          if (prop.reversePrompt != null) () => _reverse(topic, item, prop),
        ],
    ],
  ];

  /// "Which is shown on the map?" with four item names.
  ExamQuestion? _map(ExamTopic topic, ExamItem item) {
    final (options, answer) = _withDistractors(item.name, [
      for (final other in topic.items) other.name,
    ]);
    if (options == null) return null;
    return ExamQuestion(
      subject: item.id,
      prompt: topic.mapPrompt!,
      options: options,
      answerIndex: answer,
      highlight: item.point == null ? item.provinces.toSet() : const {},
      marker: item.point,
      reveal: item.provinces.toSet(),
    );
  }

  ExamQuestion _find(ExamTopic topic, ExamItem item) => ExamQuestion(
    subject: item.id,
    prompt: _fill(topic.findPrompt!, '{name}', item.name),
    accepted: item.provinces.toSet(),
    answerName: item.name,
    reveal: item.provinces.toSet(),
    marker: item.point,
  );

  ExamQuestion? _prop(ExamTopic topic, ExamItem item, ExamProp prop) {
    final correct = item.props[prop.id]!;
    final keys = _valueKeys(topic, prop).toList()..remove(correct);
    final (options, answer) = _withDistractors(prop.nameOf(correct), [
      for (final k in keys) prop.nameOf(k),
    ]);
    if (options == null) return null;
    return ExamQuestion(
      subject: item.id,
      prompt: _fill(prop.prompt, '{name}', item.name),
      options: options,
      answerIndex: answer,
      reveal: item.provinces.toSet(),
    );
  }

  /// "Plate 34 is which province?": other items with a different value.
  ExamQuestion? _reverse(ExamTopic topic, ExamItem item, ExamProp prop) {
    final value = item.props[prop.id]!;
    final (options, answer) = _withDistractors(item.name, [
      for (final other in topic.items)
        if (other.props[prop.id] != value) other.name,
    ]);
    if (options == null) return null;
    return ExamQuestion(
      subject: item.id,
      prompt: _fill(prop.reversePrompt!, '{value}', prop.nameOf(value)),
      options: options,
      answerIndex: answer,
      reveal: item.provinces.toSet(),
    );
  }

  ExamQuestion _fact(ExamFact fact) {
    final options = [fact.answer, ...fact.wrong]..shuffle(random);
    return ExamQuestion(
      subject: fact.id,
      prompt: fact.question,
      options: options,
      answerIndex: options.indexOf(fact.answer),
      reveal: fact.provinces.toSet(),
    );
  }

  Set<String> _valueKeys(ExamTopic topic, ExamProp prop) =>
      prop.values.isNotEmpty
      ? prop.values.keys.toSet()
      : {for (final i in topic.items) ?i.props[prop.id]};

  /// [correct] and three different others from [pool], shuffled; `null`
  /// when the pool is too small.
  (List<LocalizedText>?, int) _withDistractors(
    LocalizedText correct,
    List<LocalizedText> pool,
  ) {
    final seen = {correct.tr};
    final others = [
      for (final o in pool..shuffle(random))
        if (seen.add(o.tr)) o,
    ];
    if (others.length < 3) return (null, 0);
    final options = [correct, ...others.take(3)]..shuffle(random);
    return (options, options.indexOf(correct));
  }

  static LocalizedText _fill(
    LocalizedText template,
    String key,
    LocalizedText value,
  ) => LocalizedText(
    tr: template.tr.replaceAll(key, value.tr),
    en: template.en.replaceAll(key, value.en),
  );
}

/// A user's answer: an option index, or a tapped province.
typedef ExamAnswer = ({int? option, String? province});

/// Progress through one round; immutable.
class ExamRound {
  const new(this.questions, {this.answers = const [], this.index = 0});

  final List<ExamQuestion> questions;
  final List<ExamAnswer> answers;
  final int index;

  int get length => questions.length;
  bool get isShortened => length < ExamQuestionGenerator.roundLength;
  bool get isFinished => index >= length;
  ExamQuestion get current => questions[index];
  bool get isAnswered => answers.length > index;
  ExamAnswer? get currentAnswer => isAnswered ? answers[index] : null;

  bool isCorrect(int i) {
    final q = questions[i];
    final a = answers[i];
    return q.isFind
        ? q.accepted.contains(a.province)
        : a.option == q.answerIndex;
  }

  int get score =>
      [for (var i = 0; i < answers.length; i++) isCorrect(i)]
          .where((c) => c)
          .length;

  ExamRound answer(ExamAnswer answer) {
    if (isAnswered || isFinished) return this;
    return ExamRound(questions, answers: [...answers, answer], index: index);
  }

  ExamRound next() => isAnswered
      ? ExamRound(questions, answers: answers, index: index + 1)
      : this;
}
