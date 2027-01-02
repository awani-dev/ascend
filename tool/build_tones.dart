// Synthesizes the placeholder notification tones. They are original and
// contain no recording, so they carry no third-party license.
//
//   dart run tool/build_tones.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _rate = 22050;

typedef _Note = ({double at, double hz, double length, double gain});

void main() {
  final tones = <String, List<_Note>>{
    'ascend_chime': [
      (at: 0, hz: 659.3, length: 1.4, gain: 0.5),
      (at: 0.22, hz: 880, length: 1.6, gain: 0.5),
    ],
    'ascend_soft': [(at: 0, hz: 440, length: 1.8, gain: 0.45)],
    'ascend_dawn': [
      for (var bar = 0; bar < 4; bar++)
        for (final (i, hz) in [392.0, 493.9, 587.3, 784.0].indexed)
          (at: bar * 2.4 + i * 0.32, hz: hz, length: 1.5, gain: 0.45),
    ],
    // Stands in for a licensed adhan recording. See DEVELOPMENT.md.
    'ascend_adhan_placeholder': [
      for (var phrase = 0; phrase < 5; phrase++)
        for (final (i, hz) in [293.7, 349.2, 392.0, 349.2, 293.7].indexed)
          (at: phrase * 4.4 + i * 0.7, hz: hz, length: 2, gain: 0.4),
    ],
  };
  const targets = [
    'packages/ascend_native/android/src/main/res/raw',
    'packages/ascend_native/ios/ascend_native/Sources/ascend_native/Resources',
  ];
  for (final MapEntry(key: name, value: notes) in tones.entries) {
    final wav = _wav(_render(notes));
    for (final target in targets) {
      File('$target/$name.wav')
        ..createSync(recursive: true)
        ..writeAsBytesSync(wav);
    }
    stdout.writeln('$name.wav: ${wav.length ~/ 1024} KB');
  }
}

Float64List _render(List<_Note> notes) {
  final seconds = notes.map((n) => n.at + n.length).reduce(max) + 0.1;
  final samples = Float64List((seconds * _rate).ceil());
  // Bell-like partials: relative frequency, level, decay rate.
  const partials = [(1.0, 1.0, 3.0), (2.0, 0.35, 4.5), (3.01, 0.12, 7.0)];
  for (final note in notes) {
    final start = (note.at * _rate).round();
    for (var i = 0; i < note.length * _rate; i++) {
      final t = i / _rate;
      final attack = min(1, t / 0.012);
      final release = min(1, (note.length - t) / 0.08);
      var value = 0.0;
      for (final (ratio, level, decay) in partials) {
        value += level * exp(-decay * t) * sin(2 * pi * note.hz * ratio * t);
      }
      samples[start + i] += value * note.gain * attack * release;
    }
  }
  final peak = samples.fold<double>(0, (m, s) => max(m, s.abs()));
  for (var i = 0; i < samples.length; i++) {
    samples[i] *= 0.8 / peak;
  }
  return samples;
}

Uint8List _wav(Float64List samples) {
  final size = samples.length * 2;
  final data = ByteData(44 + size);
  void ascii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      data.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  data.setUint32(4, 36 + size, Endian.little);
  ascii(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  data.setUint32(40, size, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(44 + i * 2, (samples[i] * 32767).round(), Endian.little);
  }
  return data.buffer.asUint8List();
}
