import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/country.dart';

/// Questions for the team mode, in Turkish and English
/// (`assets/data/party_questions.json`). Each fits any country.
final partyQuestionsProvider = FutureProvider<List<LocalizedText>>((ref) async {
  final raw = await rootBundle.loadString(partyQuestionsAsset);
  return [
    for (final q in (jsonDecode(raw) as List<Object?>))
      LocalizedText.fromJson(q! as Map<String, Object?>),
  ];
});

const partyQuestionsAsset = 'assets/data/party_questions.json';
