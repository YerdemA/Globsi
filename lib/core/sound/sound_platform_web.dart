import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:web/web.dart' as web;

/// Web: Web Audio. Browsers keep the audio context suspended until the
/// first tap, so sounds start with the first interaction.
SoundPlayer createSoundPlayer() => _WebSoundPlayer();

class _WebSoundPlayer implements SoundPlayer {
  web.AudioContext? _context;
  final _buffers = <String, web.AudioBuffer>{};

  @override
  void load(List<String> assets) {
    try {
      final context = _context ??= web.AudioContext();
      for (final asset in assets) {
        unawaited(_decode(context, asset));
      }
    } on Object {
      // No Web Audio: stay silent.
    }
  }

  Future<void> _decode(web.AudioContext context, String asset) async {
    try {
      final data = await rootBundle.load(asset);
      final bytes = Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      _buffers[asset] = await context.decodeAudioData(bytes.buffer.toJS).toDart;
    } on Object {
      // Skipped; the other sounds still play.
    }
  }

  @override
  void play(String asset) {
    final context = _context;
    final buffer = _buffers[asset];
    if (context == null || buffer == null) return;
    try {
      if (context.state == 'suspended') unawaited(context.resume().toDart);
      context.createBufferSource()
        ..buffer = buffer
        ..connect(context.destination)
        ..start();
    } on Object {
      // Ignore.
    }
  }
}
