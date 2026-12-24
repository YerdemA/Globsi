import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:material_ui/material_ui.dart';

/// The app's sound effects. Files are made by `tool/build_sounds.dart`.
enum Sfx {
  intro('intro'),
  tap('tap'),
  correct('correct'),
  wrong('wrong'),
  roundEnd('round_end'),
  badge('badge');

  new(this.file);

  final String file;

  String get asset => 'assets/sounds/$file.wav';
}

/// Plays short sounds on one platform. Implementations never throw: a sound
/// that cannot load or play is skipped.
abstract interface class SoundPlayer {
  /// Starts loading [assets]; returns without waiting for them.
  void load(List<String> assets);

  void play(String asset);
}

/// Plays nothing (tests, unsupported platforms).
class SilentSoundPlayer implements SoundPlayer {
  @override
  void load(List<String> assets) {}

  @override
  void play(String asset) {}
}

/// The platform player; overridden in `main.dart`.
final soundPlayerProvider = Provider<SoundPlayer>((ref) => SilentSoundPlayer());

/// Whether sound effects are on (Settings). On by default.
final soundEnabledProvider = NotifierProvider<SoundEnabledNotifier, bool>(
  SoundEnabledNotifier.new,
);

class SoundEnabledNotifier extends Notifier<bool> {
  static const _key = 'soundEffects';

  @override
  bool build() => ref.read(sharedPreferencesProvider).boolOrNull(_key) ?? true;

  Future<void> setEnabled({required bool enabled}) async {
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
  }
}

/// Plays [Sfx] when sound effects are on.
class SoundEffects {
  const new(this._player, {required this.enabled});

  final SoundPlayer _player;
  final bool enabled;

  void play(Sfx sfx) {
    if (!enabled) return;
    // Browsers block sound before the first tap, so the web build skips the
    // opening sound.
    if (sfx == Sfx.intro && kIsWeb) return;
    _player.play(sfx.asset);
  }
}

final soundEffectsProvider = Provider<SoundEffects>(
  (ref) => SoundEffects(
    ref.watch(soundPlayerProvider),
    enabled: ref.watch(soundEnabledProvider),
  ),
);

/// Plays [sfx] from any widget under the app's `ProviderScope`; does
/// nothing without one (e.g. a widget tested on its own).
void playSfx(BuildContext context, Sfx sfx) {
  try {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(soundEffectsProvider).play(sfx);
  } on Object {
    // No scope: silent.
  }
}
