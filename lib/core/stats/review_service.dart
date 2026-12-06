import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/stats/review_schedule.dart';

/// Spaced repetition state, on the device only (one JSON value in
/// shared_preferences). Cleared together with the statistics.
final reviewProvider = NotifierProvider<ReviewService, ReviewSchedule>(
  ReviewService.new,
);

class ReviewService extends Notifier<ReviewSchedule> {
  static const storageKey = 'review';

  @override
  ReviewSchedule build() {
    final raw = ref.read(sharedPreferencesProvider).stringOrNull(storageKey);
    if (raw == null) return const ReviewSchedule();
    try {
      return ReviewSchedule.fromJson(jsonDecode(raw));
    } on FormatException {
      return const ReviewSchedule();
    }
  }

  Future<void> record(
    String mode,
    Iterable<({String countryId, bool correct})> results,
  ) async {
    state = state.record(mode, results);
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, jsonEncode(state.toJson()));
  }

  Future<void> reset() async {
    state = const ReviewSchedule();
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }
}
