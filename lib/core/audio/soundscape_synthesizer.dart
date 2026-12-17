import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

/// Synthesizes peaceful ambient soundscapes (Pad, Still Waters, Gentle Rain,
/// Prayer Chimes) into in-memory 16-bit PCM WAV buffers.
/// Uses `Isolate.run` for background synthesis so UI frames never drop.
class SoundscapeSynthesizer {
  static final Map<String, Uint8List> _cache = {};
  static Uint8List? _chimeCache;

  static const int _sampleRate = 22050;
  static const int _durationSeconds = 8;
  static const int _numSamples = _sampleRate * _durationSeconds;

  /// Offloads 8-second PCM WAV synthesis to a background Dart Isolate (`Isolate.run`)
  /// and caches the result in memory.
  static Future<Uint8List> getWavBytesAsync(String soundscapeId) async {
    final cached = _cache[soundscapeId];
    if (cached != null) return cached;

    final wav = await Isolate.run(() => _generateWavBytes(soundscapeId));
    _cache[soundscapeId] = wav;
    return wav;
  }

  /// Synthesizes a 1.4-second crystalline sacred bell chime in a background Isolate
  /// for Declaration Studio / contemplation completion feedback.
  static Future<Uint8List> getSacredChimeWavAsync() async {
    if (_chimeCache != null) return _chimeCache!;
    final wav = await Isolate.run(_generateSacredChimeBytes);
    _chimeCache = wav;
    return wav;
  }

  static Uint8List getWavBytes(String soundscapeId) {
    final cached = _cache[soundscapeId];
    if (cached != null) return cached;

    final wav = _generateWavBytes(soundscapeId);
    _cache[soundscapeId] = wav;
    return wav;
  }

  static Uint8List _generateWavBytes(String soundscapeId) {
    final samples = Float64List(_numSamples);
    switch (soundscapeId) {
      case 'heavenly_pad':
      case 'celestial_peace':
        _synthesizeHeavenlyPad(samples);
        break;
      case 'still_waters':
        _synthesizeStillWaters(samples);
        break;
      case 'gentle_rain':
      case 'temple_rain':
        _synthesizeGentleRain(samples);
        break;
      case 'peaceful_chimes':
      case 'sacred_dawn':
        _synthesizePeacefulChimes(samples);
        break;
      default:
        _synthesizeHeavenlyPad(samples);
        break;
    }

    _applySeamlessLoopEnvelope(samples);
    return _encodePcm16Wav(samples, _sampleRate);
  }

  static Uint8List _generateSacredChimeBytes() {
    const durationSamples = 30870; // 1.4s at 22050Hz
    final samples = Float64List(durationSamples);
    // Warm Cmaj9 harmonic chime (C5 + G5 + B5 + D6)
    const freqs = [523.25, 783.99, 987.77, 1174.66];
    const weights = [0.45, 0.25, 0.18, 0.12];

    for (var i = 0; i < durationSamples; i++) {
      final t = i / _sampleRate;
      final attack = t < 0.018 ? (t / 0.018) : 1.0;
      final decay = math.exp(-t * 3.1);
      var sum = 0.0;
      for (var k = 0; k < freqs.length; k++) {
        sum += math.sin(2 * math.pi * freqs[k] * t) * weights[k];
      }
      samples[i] = (sum * attack * decay * 0.55).clamp(-0.9, 0.9);
    }
    return _encodePcm16Wav(samples, _sampleRate);
  }

  /// 1. Heavenly Pad: Warm Cmaj9 ambient sanctuary chord drone
  static void _synthesizeHeavenlyPad(Float64List out) {
    const freqs = [130.81, 196.00, 246.94, 329.63, 392.00];
    const detunes = [-0.25, 0.25, -0.35, 0.35, -0.15];

    for (var i = 0; i < _numSamples; i++) {
      final t = i / _sampleRate;
      final lfo = 0.85 + 0.15 * math.sin(2 * math.pi * 0.25 * t);
      var sum = 0.0;
      for (var fIdx = 0; fIdx < freqs.length; fIdx++) {
        final f1 = freqs[fIdx];
        final f2 = f1 + detunes[fIdx];
        sum += math.sin(2 * math.pi * f1 * t) * 0.55;
        sum += math.sin(2 * math.pi * f2 * t) * 0.45;
      }
      out[i] = (sum / freqs.length) * 0.38 * lfo;
    }
  }

  /// 2. Still Waters: Soft flowing stream using resonant pink noise + wave LFO
  static void _synthesizeStillWaters(Float64List out) {
    final rng = math.Random(42);
    var b0 = 0.0;
    var b1 = 0.0;
    var b2 = 0.0;
    var lp1 = 0.0;
    var lp2 = 0.0;

    for (var i = 0; i < _numSamples; i++) {
      final t = i / _sampleRate;
      final white = rng.nextDouble() * 2.0 - 1.0;
      b0 = 0.99886 * b0 + white * 0.0555179;
      b1 = 0.99332 * b1 + white * 0.0750759;
      b2 = 0.96900 * b2 + white * 0.1538520;
      final pink = (b0 + b1 + b2) * 0.12;

      // Gentle LFO modulating filter warmth like a babbling brook
      final alpha = 0.10 + 0.05 * math.sin(2 * math.pi * 0.25 * t);
      lp1 += alpha * (pink - lp1);
      lp2 += alpha * (lp1 - lp2);

      // Subtle sub-harmonic warmth
      final pad = math.sin(2 * math.pi * 130.81 * t) * 0.04 +
          math.sin(2 * math.pi * 196.00 * t) * 0.03;

      out[i] = (lp2 * 2.4 + pad).clamp(-0.85, 0.85);
    }
  }

  /// 3. Gentle Rain: Relaxing low-pass rainfall texture
  static void _synthesizeGentleRain(Float64List out) {
    final rng = math.Random(108);
    var lp1 = 0.0;
    var lp2 = 0.0;
    var b0 = 0.0;
    var b1 = 0.0;

    for (var i = 0; i < _numSamples; i++) {
      final t = i / _sampleRate;
      final white = rng.nextDouble() * 2.0 - 1.0;
      b0 = 0.995 * b0 + white * 0.06;
      b1 = 0.980 * b1 + white * 0.12;
      final rainRaw = (b0 + b1 + white * 0.08) * 0.22;

      lp1 += 0.18 * (rainRaw - lp1);
      lp2 += 0.18 * (lp1 - lp2);

      final breezeLfo = 0.88 + 0.12 * math.sin(2 * math.pi * 0.125 * t);
      out[i] = (lp2 * breezeLfo * 1.8).clamp(-0.85, 0.85);
    }
  }

  /// 4. Peaceful Chimes: Warm ambient pad + soft harmonic prayer bells
  static void _synthesizePeacefulChimes(Float64List out) {
    _synthesizeHeavenlyPad(out);

    // Overlay 4 gentle harmonic bell chimes across the 8-second loop
    const chimeTimes = [0.4, 2.3, 4.4, 6.2];
    const chimeFreqs = [523.25, 659.25, 783.99, 1046.50]; // C5, E5, G5, C6

    for (var c = 0; c < chimeTimes.length; c++) {
      final startSample = (chimeTimes[c] * _sampleRate).toInt();
      final freq = chimeFreqs[c];
      final bellLen = (_sampleRate * 3.2).toInt();

      for (var j = 0; j < bellLen; j++) {
        final idx = (startSample + j) % _numSamples;
        final dt = j / _sampleRate;
        final attack = dt < 0.03 ? (dt / 0.03) : 1.0;
        final decay = math.exp(-dt * 1.9);
        final bell = (math.sin(2 * math.pi * freq * dt) * 0.75 +
                math.sin(2 * math.pi * freq * 2.0 * dt) * 0.25) *
            attack *
            decay *
            0.22;
        out[idx] = (out[idx] * 0.85 + bell).clamp(-0.9, 0.9);
      }
    }
  }

  /// Smooth fade-in/out over 80ms at buffer edges to prevent any loop click
  static void _applySeamlessLoopEnvelope(Float64List samples) {
    final fadeSamples = (_sampleRate * 0.08).toInt();
    for (var i = 0; i < fadeSamples; i++) {
      final gain = 0.5 * (1.0 - math.cos(math.pi * i / fadeSamples));
      samples[i] *= gain;
      samples[_numSamples - 1 - i] *= gain;
    }
  }

  /// Encodes normalized [-1.0, 1.0] mono samples into a valid 16-bit PCM WAV file
  static Uint8List _encodePcm16Wav(Float64List samples, int sampleRate) {
    final dataSize = samples.length * 2;
    final fileSize = 36 + dataSize;
    final buffer = ByteData(44 + dataSize);

    // "RIFF" chunk descriptor
    buffer.setUint8(0, 0x52); // R
    buffer.setUint8(1, 0x49); // I
    buffer.setUint8(2, 0x46); // F
    buffer.setUint8(3, 0x46); // F
    buffer.setUint32(4, fileSize, Endian.little);
    buffer.setUint8(8, 0x57); // W
    buffer.setUint8(9, 0x41); // A
    buffer.setUint8(10, 0x56); // V
    buffer.setUint8(11, 0x45); // E

    // "fmt " sub-chunk
    buffer.setUint8(12, 0x66); // f
    buffer.setUint8(13, 0x6D); // m
    buffer.setUint8(14, 0x74); // t
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little); // Subchunk1Size (16 for PCM)
    buffer.setUint16(20, 1, Endian.little); // AudioFormat (1 = PCM)
    buffer.setUint16(22, 1, Endian.little); // NumChannels (1 = mono)
    buffer.setUint32(24, sampleRate, Endian.little); // SampleRate
    buffer.setUint32(28, sampleRate * 2, Endian.little); // ByteRate
    buffer.setUint16(32, 2, Endian.little); // BlockAlign
    buffer.setUint16(34, 16, Endian.little); // BitsPerSample

    // "data" sub-chunk
    buffer.setUint8(36, 0x64); // d
    buffer.setUint8(37, 0x61); // a
    buffer.setUint8(38, 0x74); // t
    buffer.setUint8(39, 0x61); // a
    buffer.setUint32(40, dataSize, Endian.little);

    var offset = 44;
    for (var i = 0; i < samples.length; i++) {
      final clamped = samples[i].clamp(-1.0, 1.0);
      final pcm = (clamped * 32767.0).round().clamp(-32768, 32767);
      buffer.setInt16(offset, pcm, Endian.little);
      offset += 2;
    }

    return buffer.buffer.asUint8List();
  }
}
