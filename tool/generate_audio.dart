// One-off script: synthesizes real WAV audio for the game (no external
// assets needed). Run with: dart run tool/generate_audio.dart
//
// Loop tracks (bgm_*) are built from sine components whose frequency is
// snapped so that (frequency * loopDuration) is a whole number of cycles.
// That guarantees the waveform's value AND slope match at t=0 and t=duration,
// so looping produces no audible click/pop.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int sampleRate = 44100;

void main() {
  final dir = Directory('assets/audio');
  if (!dir.existsSync()) dir.createSync(recursive: true);

  writeWav('${dir.path}/coin.wav', generateCoin());
  writeWav('${dir.path}/crash.wav', generateCrash());
  writeWav('${dir.path}/bgm_beach.wav', generateBeachLoop());
  writeWav('${dir.path}/bgm_desert.wav', generateDesertLoop());
  writeWav('${dir.path}/bgm_winter.wav', generateWinterLoop());
  writeWav('${dir.path}/bgm_hot.wav', generateHotLoop());

  // ignore: avoid_print
  print('Generated 6 audio files in ${dir.path}');
}

// ---------------------------------------------------------------------------
// WAV writing (16-bit PCM, mono)
// ---------------------------------------------------------------------------

void writeWav(String path, List<double> samples) {
  final int dataSize = samples.length * 2;
  final int byteRate = sampleRate * 2;
  final bytes = BytesBuilder();

  void writeString(String s) => bytes.add(s.codeUnits);
  void writeUint32(int v) {
    final b = ByteData(4)..setUint32(0, v, Endian.little);
    bytes.add(b.buffer.asUint8List());
  }

  void writeUint16(int v) {
    final b = ByteData(2)..setUint16(0, v, Endian.little);
    bytes.add(b.buffer.asUint8List());
  }

  writeString('RIFF');
  writeUint32(36 + dataSize);
  writeString('WAVE');
  writeString('fmt ');
  writeUint32(16);
  writeUint16(1); // PCM
  writeUint16(1); // mono
  writeUint32(sampleRate);
  writeUint32(byteRate);
  writeUint16(2); // block align
  writeUint16(16); // bits per sample
  writeString('data');
  writeUint32(dataSize);

  final sampleBytes = Uint8List(dataSize);
  final bd = ByteData.view(sampleBytes.buffer);
  for (var i = 0; i < samples.length; i++) {
    final clamped = samples[i].clamp(-1.0, 1.0);
    bd.setInt16(i * 2, (clamped * 32767).round(), Endian.little);
  }
  bytes.add(sampleBytes);

  File(path).writeAsBytesSync(bytes.toBytes());
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

double _snapFreq(double base, double duration) {
  final cycles = (base * duration).round().clamp(1, 1 << 20);
  return cycles / duration;
}

/// Small deterministic PRNG so re-runs are reproducible.
class _Rng {
  int _s = 0x2545F4914F6CDD1D;
  double next() {
    _s ^= _s << 13;
    _s ^= _s >> 7;
    _s ^= _s << 17;
    return ((_s & 0xFFFFFFFF) / 0xFFFFFFFF) * 2 - 1;
  }
}

final _rng = _Rng();

/// A single enveloped tone (attack -> linear decay to 0). Starts and ends
/// at 0 amplitude, safe to concatenate without clicks.
List<double> _tone(
  double freq,
  double duration, {
  double attack = 0.01,
  double? decay,
  double volume = 0.6,
}) {
  final n = (duration * sampleRate).round();
  decay ??= duration - attack;
  final out = List<double>.filled(n, 0.0);
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    double env;
    if (t < attack) {
      env = t / attack;
    } else {
      env = math.max(0.0, 1 - (t - attack) / decay);
    }
    out[i] = math.sin(2 * math.pi * freq * t) * env * volume;
  }
  return out;
}

/// A looping chord pad. `lfoCyclesPerLoop` must be a whole number so the
/// amplitude LFO itself stays seamless across the loop boundary.
List<double> _chordPad({
  required double duration,
  required List<double> freqs,
  required List<double> amps,
  int lfoCyclesPerLoop = 2,
  double lfoDepth = 0.15,
}) {
  final n = (duration * sampleRate).round();
  final snapped = freqs.map((f) => _snapFreq(f, duration)).toList();
  final totalAmp = amps.fold<double>(0, (a, b) => a + b);
  final out = List<double>.filled(n, 0.0);
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    double v = 0;
    for (var k = 0; k < snapped.length; k++) {
      v += math.sin(2 * math.pi * snapped[k] * t) * amps[k];
    }
    v /= totalAmp;
    final lfo = (1.0 - lfoDepth) +
        lfoDepth * (0.5 + 0.5 * math.sin(2 * math.pi * lfoCyclesPerLoop * t / duration));
    out[i] = v * lfo * 0.5;
  }
  return out;
}

/// Adds short percussive blips evenly spaced around the loop, wrapping via
/// modulo so the buffer stays seamless. Decays fast enough to be silent
/// again before the next pulse (or the loop wrap point).
void _addPulses(
  List<double> base, {
  required double duration,
  required int pulsesPerLoop,
  required double pulseDur,
  required double amp,
  double? toneFreq,
  bool noise = false,
}) {
  final n = base.length;
  final spacing = duration / pulsesPerLoop;
  final pn = (pulseDur * sampleRate).round();
  for (var p = 0; p < pulsesPerLoop; p++) {
    final startIdx = (p * spacing * sampleRate).round();
    for (var i = 0; i < pn; i++) {
      final idx = (startIdx + i) % n;
      final t = i / sampleRate;
      final env = math.exp(-t * (7 / pulseDur));
      final s = noise ? _rng.next() : math.sin(2 * math.pi * (toneFreq ?? 100) * t);
      base[idx] += s * env * amp;
    }
  }
}

/// Slow noise "wash" with a smooth 0->1->0 envelope (sin(pi*phase)), used
/// for the beach loop's wave sound. Also wraps via modulo.
void _addWaveWash(
  List<double> base, {
  required double duration,
  required int washesPerLoop,
  required double washDur,
  required double amp,
}) {
  final n = base.length;
  final spacing = duration / washesPerLoop;
  final wn = (washDur * sampleRate).round();
  for (var w = 0; w < washesPerLoop; w++) {
    final startIdx = (w * spacing * sampleRate).round();
    for (var i = 0; i < wn; i++) {
      final idx = (startIdx + i) % n;
      final phase = i / wn;
      final env = math.sin(math.pi * phase);
      base[idx] += _rng.next() * env * amp;
    }
  }
}

double _tanh(double x) {
  final e2x = math.exp(2 * x);
  return (e2x - 1) / (e2x + 1);
}

List<double> _softClip(List<double> s, double drive) {
  final norm = _tanh(drive);
  return s.map((v) => _tanh(v * drive) / norm).toList();
}

// ---------------------------------------------------------------------------
// SFX
// ---------------------------------------------------------------------------

List<double> generateCoin() {
  const freqs = [1046.5, 1318.5, 1568.0]; // C6 E6 G6 - bright ascending chime
  const noteDur = 0.075;
  final out = <double>[];
  for (final f in freqs) {
    out.addAll(_tone(f, noteDur, attack: 0.004, decay: noteDur - 0.004, volume: 0.5));
  }
  return out;
}

List<double> generateCrash() {
  final n = (0.45 * sampleRate).round();
  final out = List<double>.filled(n, 0.0);
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    final env = math.exp(-t * 9);
    final noise = _rng.next() * 0.5;
    final thudFreq = 140 - t * 90;
    final thud = math.sin(2 * math.pi * thudFreq * t) * 0.6;
    out[i] = (noise + thud) * env;
  }
  return out;
}

// ---------------------------------------------------------------------------
// BGM loops (one per theme, all seamless)
// ---------------------------------------------------------------------------

List<double> generateBeachLoop() {
  const duration = 6.0;
  final out = _chordPad(
    duration: duration,
    freqs: [261.63, 329.63, 392.00, 523.25], // C E G C - bright major
    amps: [0.9, 0.7, 0.7, 0.4],
    lfoCyclesPerLoop: 3,
    lfoDepth: 0.2,
  );
  _addWaveWash(out, duration: duration, washesPerLoop: 3, washDur: 1.6, amp: 0.05);
  return out;
}

List<double> generateDesertLoop() {
  const duration = 6.0;
  final out = _chordPad(
    duration: duration,
    freqs: [220.00, 261.63, 293.66, 329.63], // A C D E - dry pentatonic drone
    amps: [0.9, 0.5, 0.5, 0.4],
    lfoCyclesPerLoop: 2,
    lfoDepth: 0.12,
  );
  _addPulses(out, duration: duration, pulsesPerLoop: 8, pulseDur: 0.06, amp: 0.05, noise: true);
  return out;
}

List<double> generateWinterLoop() {
  const duration = 7.0;
  final out = _chordPad(
    duration: duration,
    freqs: [329.63, 392.00, 493.88, 659.25], // E G B E - airy/delicate
    amps: [0.7, 0.6, 0.6, 0.35],
    lfoCyclesPerLoop: 2,
    lfoDepth: 0.25,
  );
  _addPulses(out, duration: duration, pulsesPerLoop: 3, pulseDur: 0.5, amp: 0.08, toneFreq: 1046.5);
  return out;
}

List<double> generateHotLoop() {
  const duration = 5.0;
  var out = _chordPad(
    duration: duration,
    freqs: [73.42, 146.83, 207.65], // D2 D3 Ab3 - tense low drone (tritone)
    amps: [1.0, 0.7, 0.6],
    lfoCyclesPerLoop: 5,
    lfoDepth: 0.3,
  );
  _addPulses(out, duration: duration, pulsesPerLoop: 4, pulseDur: 0.18, amp: 0.35, toneFreq: 65);
  out = _softClip(out, 1.6);
  return out;
}
