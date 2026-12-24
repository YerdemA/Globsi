import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/sound/sound_effects.dart';

import '../../tool/build_sounds.dart';

void main() {
  test('there is one synthesized sound per effect', () {
    expect(sounds.keys.toSet(), {for (final s in Sfx.values) s.file});
  });

  for (final MapEntry(:key, :value) in sounds.entries) {
    group(key, () {
      final samples = value();

      test('is short, soft and click-free', () {
        expect(samples.length / sampleRate, lessThan(1.5));
        var peak = 0.0;
        for (final s in samples) {
          peak = s.abs() > peak ? s.abs() : peak;
        }
        expect(peak, inInclusiveRange(0.2, 0.5));
        expect(samples.first.abs(), lessThan(0.01));
        expect(samples.last.abs(), lessThan(0.01));
      });

      test('is deterministic and matches the committed asset', () {
        final bytes = encodeWav(samples);
        expect(encodeWav(value()), bytes);
        expect(
          File('assets/sounds/$key.wav').readAsBytesSync(),
          bytes,
          reason: 'run dart run tool/build_sounds.dart',
        );
      });
    });
  }

  test('writes a valid 16-bit mono WAV header', () {
    final wav = encodeWav(Float64List.fromList([0, 1, -1]));
    final header = ByteData.sublistView(wav);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    expect(header.getUint16(22, Endian.little), 1);
    expect(header.getUint32(24, Endian.little), sampleRate);
    expect(header.getUint16(34, Endian.little), 16);
    expect(header.getUint32(40, Endian.little), 6);
    expect(header.getInt16(46, Endian.little), 32767);
    expect(header.getInt16(48, Endian.little), -32767);
  });
}
