import 'package:globsi/core/sound/sound_effects.dart';

/// Records what would have been played.
class RecordingSoundPlayer implements SoundPlayer {
  final played = <String>[];

  @override
  void load(List<String> assets) {}

  @override
  void play(String asset) => played.add(asset);
}
