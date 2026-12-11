import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'recording_sound_player.dart';

void main() {
  late RecordingSoundPlayer player;

  Future<ProviderContainer> containerWith(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    final instance = await SharedPreferences.getInstance();
    player = RecordingSoundPlayer();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(instance),
        soundPlayerProvider.overrideWithValue(player),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('sound effects are on by default and play their asset', () async {
    final container = await containerWith({});
    expect(container.read(soundEnabledProvider), isTrue);
    container.read(soundEffectsProvider).play(Sfx.correct);
    expect(player.played, ['assets/sounds/correct.wav']);
  });

  test('turned off, nothing plays and the choice is kept', () async {
    final container = await containerWith({});
    await container
        .read(soundEnabledProvider.notifier)
        .setEnabled(enabled: false);
    container.read(soundEffectsProvider).play(Sfx.tap);
    expect(player.played, isEmpty);
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getBool('soundEffects'), isFalse);
  });

  test('a corrupted setting reads as on', () async {
    final container = await containerWith({'soundEffects': 'yes'});
    expect(container.read(soundEnabledProvider), isTrue);
  });

  test('every effect has a generated file', () {
    for (final sfx in Sfx.values) {
      expect(sfx.asset, 'assets/sounds/${sfx.file}.wav');
    }
  });
}
