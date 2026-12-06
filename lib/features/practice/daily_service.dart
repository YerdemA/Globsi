import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/features/practice/engine/daily_challenge.dart';

/// Completed daily challenges, on the device only. Cleared with the stats.
final dailyProvider = NotifierProvider<DailyService, DailyHistory>(
  DailyService.new,
);

/// Today's date; replaceable in tests.
final todayProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class DailyService extends Notifier<DailyHistory> {
  static const storageKey = 'daily';

  @override
  DailyHistory build() {
    final raw = ref.read(sharedPreferencesProvider).stringOrNull(storageKey);
    if (raw == null) return const DailyHistory();
    try {
      return DailyHistory.fromJson(jsonDecode(raw));
    } on FormatException {
      return const DailyHistory();
    }
  }

  Future<void> record(DateTime day, int score) async {
    state = state.record(day, score);
    await ref
        .read(sharedPreferencesProvider)
        .setString(storageKey, jsonEncode(state.toJson()));
  }

  Future<void> reset() async {
    state = const DailyHistory();
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }
}
