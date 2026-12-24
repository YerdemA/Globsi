import 'dart:async';

import 'package:flutter/services.dart';
import 'package:globsi/core/sound/sound_effects.dart';

/// Android: `SoundPool` behind the `globsi/sound` channel
/// (`android/.../SoundEffects.kt`). The web build uses
/// `sound_platform_web.dart` instead.
SoundPlayer createSoundPlayer() => _ChannelSoundPlayer();

class _ChannelSoundPlayer implements SoundPlayer {
  static const _channel = MethodChannel('globsi/sound');

  @override
  void load(List<String> assets) => _call('load', {'assets': assets});

  @override
  void play(String asset) => _call('play', {'asset': asset});

  // Errors (e.g. no handler on other platforms) are ignored: sound is
  // never worth breaking the app for.
  void _call(String method, Map<String, Object> arguments) => unawaited(
    _channel
        .invokeMethod<void>(method, arguments)
        .then((_) {}, onError: (_) {}),
  );
}
