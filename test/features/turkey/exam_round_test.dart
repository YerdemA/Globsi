import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';
import 'package:globsi/features/turkey/engine/exam_round.dart';

void main() {
  final provinces = [
    for (final p in (jsonDecode(
      File('assets/data/tr/provinces.json').readAsStringSync(),
    ) as List).cast<Map<String, Object?>>())
      Province.fromJson(p),
  ];
  final data = ExamData.fromJson(
    jsonDecode(File('assets/data/tr/exam.json').readAsStringSync())
        as Map<String, Object?>,
    provinces,
  );
  final provinceIds = {for (final p in provinces) p.id};

  group('data', () {
    test('81 provinces, seven regions', () {
      expect(provinces, hasLength(81));
      expect({for (final p in provinces) p.region}, Region.values.toSet());
      expect(provinces.map((p) => p.plate), List.generate(81, (i) => i + 1));
    });

    test('every referenced province exists and props have known values', () {
      for (final topic in data.topics) {
        for (final item in topic.items) {
          expect(
            item.provinces.toSet().difference(provinceIds),
            isEmpty,
            reason: item.id,
          );
          for (final prop in topic.props) {
            final value = item.props[prop.id];
            expect(value, isNotNull, reason: '${item.id}.${prop.id}');
            if (prop.values.isNotEmpty) {
              expect(prop.values, contains(value), reason: item.id);
            }
          }
        }
      }
      for (final fact in data.facts) {
        expect(fact.wrong, hasLength(3), reason: fact.id);
        expect(fact.provinces.toSet().difference(provinceIds), isEmpty);
        final answers = {fact.answer.tr, for (final w in fact.wrong) w.tr};
        expect(answers, hasLength(4), reason: fact.id);
      }
    });

    test('item ids are unique across topics', () {
      final ids = [
        for (final t in data.topics) ...t.items.map((i) => i.id),
        ...data.facts.map((f) => f.id),
      ];
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('each topic can fill a round', () {
      for (final id in data.topicIds) {
        final round = ExamQuestionGenerator(
          data: data,
          random: Random(1),
        ).generateRound({id});
        expect(round, hasLength(10), reason: id);
        // The same item never comes twice with the same question.
        expect(
          {for (final q in round) (q.subject, q.prompt.tr)},
          hasLength(10),
          reason: id,
        );
      }
    });
  });

  group('generator', () {
    test('questions are well formed for many seeds', () {
      for (var seed = 0; seed < 50; seed++) {
        final round = ExamQuestionGenerator(
          data: data,
          random: Random(seed),
        ).generateRound(data.topicIds.toSet());
        expect(round, hasLength(10));
        expect({for (final q in round) q.subject}, hasLength(10));
        for (final q in round) {
          if (q.isFind) {
            expect(q.accepted, isNotEmpty);
            expect(q.answerName, isNotNull);
          } else {
            expect(q.options, hasLength(4));
            expect({for (final o in q.options) o.tr}, hasLength(4));
            expect(q.answerIndex, inInclusiveRange(0, 3));
          }
          expect(q.prompt.tr, isNot(contains('{')));
          expect(q.prompt.en, isNot(contains('{')));
        }
      }
    });

    test('a mixed round draws from several topics', () {
      final round = ExamQuestionGenerator(
        data: data,
        random: Random(3),
      ).generateRound(data.topicIds.toSet());
      final topicOf = {
        for (final t in data.topics)
          for (final i in t.items) i.id: t.id,
        for (final f in data.facts) f.id: ExamData.factsId,
      };
      expect(
        {for (final q in round) topicOf[q.subject]}.length,
        greaterThan(4),
      );
    });

    test('plate questions name the right province', () {
      final round = ExamQuestionGenerator(
        data: data,
        random: Random(7),
      ).generateRound({'provinces'}, length: 81);
      final reverse = round.where((q) => q.prompt.tr.startsWith('Plaka kodu'));
      expect(reverse, isNotEmpty);
      for (final q in reverse) {
        final plate = RegExp(r'\d+').firstMatch(q.prompt.tr)![0]!;
        final province = provinces.firstWhere((p) => p.id == plate);
        expect(q.answer.tr, province.name);
      }
    });

    test('shaded provinces have one right answer among the options', () {
      for (final topic in data.topics) {
        final byName = {for (final i in topic.items) i.name.tr: i};
        final round = ExamQuestionGenerator(
          data: data,
          random: Random(5),
        ).generateRound({topic.id}, length: 500);
        for (final q in round.where((q) => q.highlight.isNotEmpty)) {
          final right = [
            for (final o in q.options)
              if ({
                ...byName[o.tr]!.provinces,
                ...byName[o.tr]!.alsoIn,
              }.containsAll(q.highlight))
                o.tr,
          ];
          expect(right, [q.answer.tr], reason: q.prompt.tr);
        }
      }
    });

    test('find questions accept every province that fits', () {
      final round = ExamQuestionGenerator(
        data: data,
        random: Random(5),
      ).generateRound({'climate'}, length: 100);
      final steppe = round.firstWhere(
        (q) => q.isFind && q.subject == 'karasal_iklim',
      );
      // Kırşehir, Yozgat, Karaman.
      expect(steppe.accepted, containsAll(['40', '66', '70']));
      expect(steppe.answer.tr, contains('Konya'));
    });

    test('disputed values are not offered as wrong answers', () {
      for (var seed = 0; seed < 20; seed++) {
        final round = ExamQuestionGenerator(
          data: data,
          random: Random(seed),
        ).generateRound({'lakes'}, length: 200);
        final salda = round.firstWhere(
          (q) => q.subject == 'salda' && q.prompt.tr.contains('oluşumuna'),
        );
        expect(salda.answer.tr, 'Karstik');
        expect([
          for (final o in salda.options) o.tr,
        ], isNot(contains('Tektonik')));
      }
    });

    test('heavier items are asked more often', () {
      var asked = 0;
      for (var seed = 0; seed < 40; seed++) {
        final round = ExamQuestionGenerator(
          data: data,
          random: Random(seed),
          weight: (id) => id == 'il34' ? 12 : 1,
        ).generateRound({'provinces'});
        if (round.any((q) => q.subject == 'il34')) asked++;
      }
      // About 5 of 40 with equal weights.
      expect(asked, greaterThan(15));
    });

    test('map questions shade or mark the item', () {
      final round = ExamQuestionGenerator(
        data: data,
        random: Random(11),
      ).generateRound({'lakes', 'crops'}, length: 40);
      for (final q in round.where((q) => q.hasMap && !q.isFind)) {
        expect(q.highlight.isNotEmpty || q.marker != null, isTrue);
      }
    });
  });

  group('round', () {
    const options = [
      ExamQuestion(
        topicId: 't',
        subject: 'a',
        prompt: LocalizedTextStub.q,
        options: [
          LocalizedTextStub.a,
          LocalizedTextStub.b,
          LocalizedTextStub.c,
          LocalizedTextStub.d,
        ],
        answerIndex: 2,
      ),
      ExamQuestion(
        topicId: 't',
        subject: 'b',
        prompt: LocalizedTextStub.q,
        accepted: {'06'},
        answerName: LocalizedTextStub.a,
      ),
    ];

    test('scores options and taps, one answer per question', () {
      var round = const ExamRound(options);
      round = round.answer((option: 2, province: null));
      expect(round.answer((option: 0, province: null)).answers, hasLength(1));
      expect(round.isCorrect(0), isTrue);
      round = round.next().answer((option: null, province: '34'));
      expect(round.isCorrect(1), isFalse);
      expect(round.score, 1);
      round = round.next();
      expect(round.isFinished, isTrue);
    });

    test('next does nothing before answering', () {
      const round = ExamRound(options);
      expect(round.next().index, 0);
    });
  });
}

abstract final class LocalizedTextStub {
  static const q = LocalizedText(tr: 'S', en: 'Q');
  static const a = LocalizedText(tr: 'A', en: 'A');
  static const b = LocalizedText(tr: 'B', en: 'B');
  static const c = LocalizedText(tr: 'C', en: 'C');
  static const d = LocalizedText(tr: 'D', en: 'D');
}
