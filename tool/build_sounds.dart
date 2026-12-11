// Synthesizes the app's short sound effects into `assets/sounds/*.wav`.
//
// Everything is made here from sine waves and a little noise, so there is
// no third-party audio to license. Output is deterministic: the same code
// always writes the same bytes.
//
//   dart run tool/build_sounds.dart

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Samples per second. High enough for the few kHz these sounds use, low
/// enough to keep the files small.
const sampleRate = 16000;

/// File name (without `.wav`) → sound, in the order they are written.
final Map<String, Float64List Function()> sounds = {
  'intro': _intro,
  'tap': _tap,
  'correct': _correct,
  'wrong': _wrong,
  'round_end': _roundEnd,
  'badge': _badge,
};

void main() {
  final dir = Directory('assets/sounds')..createSync(recursive: true);
  var total = 0;
  for (final MapEntry(:key, :value) in sounds.entries) {
    final bytes = encodeWav(value());
    File('${dir.path}/$key.wav').writeAsBytesSync(bytes);
    total += bytes.length;
    stdout.writeln('$key.wav  ${bytes.length} B');
  }
  stdout.writeln('total     $total B');
}

/// 16-bit mono PCM WAV of [samples] in -1..1.
Uint8List encodeWav(Float64List samples, {int rate = sampleRate}) {
  final dataSize = samples.length * 2;
  final out = ByteData(44 + dataSize);
  void ascii(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      out.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  out.setUint32(4, 36 + dataSize, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  out
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  out.setUint32(40, dataSize, Endian.little);
  for (final (i, s) in samples.indexed) {
    out.setInt16(
      44 + i * 2,
      (s.clamp(-1.0, 1.0) * 32767).round(),
      Endian.little,
    );
  }
  return out.buffer.asUint8List();
}

// --- Building blocks -------------------------------------------------------

Float64List _silence(double seconds) =>
    Float64List((seconds * sampleRate).round());

/// A bell-like note: a sine with a soft second and third harmonic, a short
/// attack and an exponential decay.
void _note(
  Float64List buffer,
  double start,
  double frequency,
  double length, {
  double gain = 1,
  double decay = 6,
  double attack = 0.004,
  double harmonics = 0.25,
}) {
  final from = (start * sampleRate).round();
  final count = (length * sampleRate).round();
  for (var i = 0; i < count && from + i < buffer.length; i++) {
    final t = i / sampleRate;
    final envelope = min(1, t / attack) * exp(-decay * t);
    final phase = 2 * pi * frequency * t;
    final wave =
        sin(phase) +
        harmonics * sin(2 * phase) * exp(-decay * t) +
        harmonics * 0.4 * sin(3 * phase) * exp(-2 * decay * t);
    buffer[from + i] += gain * envelope * wave;
  }
}

/// Scales [buffer] so its loudest sample is [peak], and fades the last few
/// milliseconds to silence so the sound never ends with a click.
Float64List _finish(Float64List buffer, double peak) {
  var loudest = 0.0;
  for (final s in buffer) {
    loudest = max(loudest, s.abs());
  }
  if (loudest == 0) return buffer;
  final fade = min(buffer.length, (0.01 * sampleRate).round());
  for (var i = 0; i < buffer.length; i++) {
    final tail = buffer.length - i;
    final f = tail < fade ? tail / fade : 1.0;
    buffer[i] = buffer[i] / loudest * peak * f;
  }
  return buffer;
}

double _hz(int midi) => 440 * pow(2, (midi - 69) / 12).toDouble();

// --- The sounds --------------------------------------------------------------

/// Soft open chord that rises, for the opening animation.
Float64List _intro() {
  final b = _silence(1.3);
  const notes = [60, 67, 72, 76, 79]; // C4 G4 C5 E5 G5
  for (final (i, n) in notes.indexed) {
    _note(
      b,
      i * 0.09,
      _hz(n),
      1.3 - i * 0.09,
      decay: 2.6,
      attack: 0.03,
      gain: 0.8,
      harmonics: 0.15,
    );
  }
  return _finish(b, 0.45);
}

/// Short, quiet click for taps.
Float64List _tap() {
  final b = _silence(0.035);
  _note(b, 0, 1900, 0.035, decay: 140, attack: 0.001, harmonics: 0.1);
  return _finish(b, 0.3);
}

/// Two rising notes.
Float64List _correct() {
  final b = _silence(0.38);
  _note(b, 0, _hz(84), 0.12, decay: 18); // C6
  _note(b, 0.09, _hz(91), 0.29, decay: 9); // G6
  return _finish(b, 0.45);
}

/// Two low falling notes, soft rather than harsh.
Float64List _wrong() {
  final b = _silence(0.34);
  _note(b, 0, _hz(55), 0.16, decay: 10, harmonics: 0.5, gain: 0.9); // G3
  _note(b, 0.12, _hz(52), 0.22, decay: 9, harmonics: 0.5); // E3
  return _finish(b, 0.45);
}

/// Rising major arpeggio for the end of a round.
Float64List _roundEnd() {
  final b = _silence(0.8);
  const notes = [72, 76, 79, 84]; // C5 E5 G5 C6
  for (final (i, n) in notes.indexed) {
    _note(b, i * 0.1, _hz(n), 0.8 - i * 0.1, decay: i == 3 ? 4 : 9);
  }
  return _finish(b, 0.45);
}

/// Quick sparkle of high notes for a new badge.
Float64List _badge() {
  final b = _silence(0.62);
  const notes = [84, 88, 91, 96, 100]; // C6 E6 G6 C7 E7
  for (final (i, n) in notes.indexed) {
    _note(
      b,
      i * 0.06,
      _hz(n),
      0.62 - i * 0.06,
      decay: 7,
      gain: 0.7,
      harmonics: 0.1,
    );
  }
  return _finish(b, 0.4);
}
