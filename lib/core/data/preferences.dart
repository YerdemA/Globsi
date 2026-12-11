import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main` with the instance loaded at startup.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// Reads that survive a value of the wrong type (an edited or corrupted
/// preferences file): such a value reads as missing instead of throwing.
extension SafePreferences on SharedPreferences {
  String? stringOrNull(String key) => switch (get(key)) {
    final String value => value,
    _ => null,
  };

  int? intOrNull(String key) => switch (get(key)) {
    final int value => value,
    _ => null,
  };

  bool? boolOrNull(String key) => switch (get(key)) {
    final bool value => value,
    _ => null,
  };
}
