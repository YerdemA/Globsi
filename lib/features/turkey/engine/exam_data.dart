import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/province.dart';

typedef LatLon = ({double lat, double lon});

/// A property every item of a topic has, asked as "{name}: which value?"
/// (e.g. the formation type of a lake).
class ExamProp {
  const new({
    required this.id,
    required this.prompt,
    required this.values,
    this.reversePrompt,
  });

  factory fromJson(
    Map<String, Object?> json,
    Map<String, LocalizedText> regions,
  ) {
    final values = json['values'];
    return ExamProp(
      id: json['id']! as String,
      prompt: _text(json['prompt']),
      reversePrompt: json['reversePrompt'] == null
          ? null
          : _text(json['reversePrompt']),
      values: values == 'regions'
          ? regions
          : values == 'raw'
          ? const {}
          : {
              for (final MapEntry(:key, :value)
                  in (values! as Map<String, Object?>).entries)
                key: _text(value),
            },
    );
  }

  final String id;

  /// With `{name}` for the item's name.
  final LocalizedText prompt;

  /// Asks the item by its value instead ("Plate 34 is which province?"),
  /// with `{value}`; only for values that are unique per item.
  final LocalizedText? reversePrompt;

  /// Value key → name; empty when the key itself is shown (`"raw"`, e.g.
  /// plate numbers).
  final Map<String, LocalizedText> values;

  LocalizedText nameOf(String key) =>
      values[key] ?? LocalizedText(tr: key, en: key);
}

/// One thing to learn: a crop with the provinces that grow most of it, a
/// lake with its location, a province…
class ExamItem {
  const new({
    required this.id,
    required this.name,
    this.provinces = const [],
    this.alsoIn = const [],
    this.point,
    this.props = const {},
    this.avoid = const {},
  });

  factory fromJson(Map<String, Object?> json) {
    final point = (json['point'] as List<Object?>?)?.cast<num>();
    return ExamItem(
      id: json['id']! as String,
      name: _text(json['name']),
      provinces: [
        for (final p in json['provinces'] as List<Object?>? ?? const [])
          p! as String,
      ],
      alsoIn: [
        for (final p in json['alsoIn'] as List<Object?>? ?? const [])
          p! as String,
      ],
      point: point == null
          ? null
          : (lat: point[0].toDouble(), lon: point[1].toDouble()),
      props: {
        for (final MapEntry(:key, :value)
            in (json['props'] as Map<String, Object?>? ?? const {}).entries)
          key: value! as String,
      },
      avoid: {
        for (final MapEntry(:key, :value)
            in (json['avoid'] as Map<String, Object?>? ?? const {}).entries)
          key: (value! as List<Object?>).cast<String>().toSet(),
      },
    );
  }

  final String id;
  final LocalizedText name;

  /// Provinces it is in (or grown in most); tapping one of them answers a
  /// "find" question, and they are shaded on the map.
  final List<String> provinces;

  /// Other provinces where it is also found (or grown): right answers to a
  /// "find" question too, but not shaded as the clue.
  final List<String> alsoIn;

  /// Exact place for points (lakes, mountains), circled on the map.
  final LatLon? point;

  /// [ExamProp.id] → value key.
  final Map<String, String> props;

  /// [ExamProp.id] → values some textbooks give instead (a lake called both
  /// tectonic and karst); never offered as wrong answers.
  final Map<String, Set<String>> avoid;
}

/// A group of items asked together (crops, lakes…).
class ExamTopic {
  const new({
    required this.id,
    required this.title,
    required this.items,
    this.mapPrompt,
    this.findPrompt,
    this.props = const [],
  });

  factory fromJson(
    Map<String, Object?> json,
    Map<String, LocalizedText> regions,
  ) => ExamTopic(
    id: json['id']! as String,
    title: _text(json['title']),
    mapPrompt: json['mapPrompt'] == null ? null : _text(json['mapPrompt']),
    findPrompt: json['findPrompt'] == null ? null : _text(json['findPrompt']),
    props: [
      for (final p in json['props'] as List<Object?>? ?? const [])
        ExamProp.fromJson(p! as Map<String, Object?>, regions),
    ],
    items: [
      for (final i in json['items']! as List<Object?>)
        ExamItem.fromJson(i! as Map<String, Object?>),
    ],
  );

  final String id;
  final LocalizedText title;
  final List<ExamItem> items;

  /// "Which is shown on the map?"; `null` when the map gives no clue.
  final LocalizedText? mapPrompt;

  /// "Find {name} on the map"; `null` when not asked.
  final LocalizedText? findPrompt;
  final List<ExamProp> props;
}

/// A hand-written question with its own wrong answers.
class ExamFact {
  const new({
    required this.id,
    required this.question,
    required this.answer,
    required this.wrong,
    this.provinces = const [],
  });

  factory fromJson(Map<String, Object?> json) => ExamFact(
    id: json['id']! as String,
    question: _text(json['q']),
    answer: _text(json['a']),
    wrong: [for (final w in json['wrong']! as List<Object?>) _text(w)],
    provinces: [
      for (final p in json['provinces'] as List<Object?>? ?? const [])
        p! as String,
    ],
  );

  final String id;
  final LocalizedText question;
  final LocalizedText answer;

  /// Exactly three.
  final List<LocalizedText> wrong;

  /// Shown on the map after answering.
  final List<String> provinces;
}

/// Everything in `assets/data/tr/exam.json`, plus the provinces as a topic.
class ExamData {
  const new({
    required this.topics,
    required this.factsTitle,
    required this.facts,
    this.provinceNames = const {},
  });

  factory fromJson(Map<String, Object?> json, List<Province> provinces) {
    final regions = {
      for (final MapEntry(:key, :value)
          in (json['regions']! as Map<String, Object?>).entries)
        key: _text(value),
    };
    final provinceTopic = json['provinces']! as Map<String, Object?>;
    return ExamData(
      topics: [
        ExamTopic.fromJson({
          ...provinceTopic,
          'items': [
            for (final p in provinces)
              {
                'id': 'il${p.id}',
                'name': {'tr': p.name, 'en': p.name},
                'provinces': [p.id],
                'props': {'region': p.region.key, 'plate': p.id},
              },
          ],
        }, regions),
        for (final t in json['topics']! as List<Object?>)
          ExamTopic.fromJson(t! as Map<String, Object?>, regions),
      ],
      factsTitle: _text(json['factsTitle']),
      facts: [
        for (final f in json['facts']! as List<Object?>)
          ExamFact.fromJson(f! as Map<String, Object?>),
      ],
      provinceNames: {for (final p in provinces) p.id: p.name},
    );
  }

  /// Id of the hand-written questions among the topic choices.
  static const factsId = 'facts';

  final List<ExamTopic> topics;
  final LocalizedText factsTitle;
  final List<ExamFact> facts;

  /// Province id → name.
  final Map<String, String> provinceNames;

  /// Topic names per id, in display order.
  Map<String, String> titles(String language) => {
    for (final t in topics) t.id: t.title.resolve(language),
    factsId: factsTitle.resolve(language),
  };

  /// Topic ids in menu order, the hand-written questions last.
  List<String> get topicIds => [for (final t in topics) t.id, factsId];
}

LocalizedText _text(Object? json) =>
    LocalizedText.fromJson(json! as Map<String, Object?>);
