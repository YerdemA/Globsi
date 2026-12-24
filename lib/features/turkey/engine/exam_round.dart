import 'dart:math';

import 'package:globsi/core/data/country.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';

/// One exam-prep question. With [options] the user picks one; without
/// ([isFind]) they tap a province on the map, and any of [accepted] counts.
class ExamQuestion {
  const new({
    required this.topicId,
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

  /// [ExamTopic.id], or [ExamData.factsId].
  final String topicId;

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

  /// The right answer in words (find questions have no options): the
  /// provinces that count.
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
  new({required this.data, required this.random, this.weight});

  static const roundLength = 10;

  final ExamData data;
  final Random random;

  /// Relative chance of each item being asked (smart repetition); all equal
  /// when `null`. Must be positive.
  final double Function(String subject)? weight;

  List<ExamQuestion> generateRound(
    Set<String> topicIds, {
    int length = roundLength,
  }) {
    final queues = [
      for (final topic in data.topics)
        if (topicIds.contains(topic.id)) _drawn(_candidates(topic)),
      if (topicIds.contains(ExamData.factsId))
        _drawn([for (final f in data.facts) (f.id, () => _fact(f))]),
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

  /// Question builders in a random order, taken from the end; heavier items
  /// tend to come first (weighted sampling: random^(1 / weight)).
  List<ExamQuestion? Function()> _drawn(List<_Candidate> candidates) {
    final weights = <String, double>{};
    final keyed = [
      for (final (subject, build) in candidates)
        (
          key: pow(
            random.nextDouble(),
            1 / (weights[subject] ??= weight?.call(subject) ?? 1),
          ),
          build: build,
        ),
    ]..sort((a, b) => a.key.compareTo(b.key));
    return [for (final k in keyed) k.build];
  }

  /// Every question a topic can ask, built lazily.
  List<_Candidate> _candidates(ExamTopic topic) => [
    for (final item in topic.items) ...[
      if (topic.mapPrompt != null &&
          (item.provinces.isNotEmpty || item.point != null))
        (item.id, () => _map(topic, item)),
      if (topic.findPrompt != null && item.provinces.isNotEmpty)
        (item.id, () => _find(topic, item)),
      for (final prop in topic.props)
        if (item.props.containsKey(prop.id)) ...[
          if (_valueKeys(topic, prop).length >= 4)
            (item.id, () => _prop(topic, item, prop)),
          if (prop.reversePrompt != null)
            (item.id, () => _reverse(topic, item, prop)),
        ],
    ],
  ];

  /// "Which is shown on the map?" with four item names.
  ExamQuestion? _map(ExamTopic topic, ExamItem item) {
    final shaded = item.point == null ? item.provinces : const <String>[];
    final (options, answer) = _withDistractors(item.name, [
      for (final other in topic.items)
        if (shaded.isEmpty || !_coversAll(other, shaded)) other.name,
    ]);
    if (options == null) return null;
    return ExamQuestion(
      topicId: topic.id,
      subject: item.id,
      prompt: topic.mapPrompt!,
      options: options,
      answerIndex: answer,
      highlight: shaded.toSet(),
      marker: item.point,
      reveal: item.provinces.toSet(),
    );
  }

  /// Whether [other] is found in every shaded province too: it would be a
  /// right answer to the map question as well.
  static bool _coversAll(ExamItem other, List<String> shaded) =>
      {...other.provinces, ...other.alsoIn}.containsAll(shaded);

  ExamQuestion _find(ExamTopic topic, ExamItem item) => ExamQuestion(
    topicId: topic.id,
    subject: item.id,
    prompt: _fill(topic.findPrompt!, '{name}', item.name),
    accepted: {...item.provinces, ...item.alsoIn},
    answerName: _provinceList(item.provinces),
    reveal: item.provinces.toSet(),
    marker: item.point,
  );

  /// The first provinces by name; a long list ends with "…".
  LocalizedText _provinceList(List<String> ids) {
    const shown = 6;
    final names = [
      for (final id in ids.take(shown)) data.provinceNames[id] ?? id,
      if (ids.length > shown) '…',
    ].join(', ');
    return LocalizedText(tr: names, en: names);
  }

  ExamQuestion? _prop(ExamTopic topic, ExamItem item, ExamProp prop) {
    final correct = item.props[prop.id]!;
    final keys = _valueKeys(topic, prop).toList()
      ..remove(correct)
      ..removeWhere(item.avoid[prop.id]?.contains ?? (_) => false);
    final (options, answer) = _withDistractors(prop.nameOf(correct), [
      for (final k in keys) prop.nameOf(k),
    ]);
    if (options == null) return null;
    return ExamQuestion(
      topicId: topic.id,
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
      topicId: topic.id,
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
      topicId: ExamData.factsId,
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

/// An item id and a builder for one question about it.
typedef _Candidate = (String, ExamQuestion? Function());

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

  /// Right or wrong for each question answered so far.
  List<bool> get results => [
    for (var i = 0; i < answers.length; i++) isCorrect(i),
  ];

  int get score => results.where((c) => c).length;

  ExamRound answer(ExamAnswer answer) {
    if (isAnswered || isFinished) return this;
    return ExamRound(questions, answers: [...answers, answer], index: index);
  }

  ExamRound next() => isAnswered
      ? ExamRound(questions, answers: answers, index: index + 1)
      : this;
}
