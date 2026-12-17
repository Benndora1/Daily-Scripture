import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../core/audio/soundscape_synthesizer.dart';
import '../core/constants/bible_translations.dart';
import '../data/devotionals_data.dart';
import '../data/soundscapes_data.dart';
import '../models/soundscape.dart';
import 'app_state_provider.dart';

class _ScriptSegment {
  final int startOffset;
  final String label;

  const _ScriptSegment(this.startOffset, this.label);
}

class AudioState {
  final AmbientSoundscape? currentSoundscape;
  final bool isPlaying;
  final bool isSynthesizing;
  final double volume;
  final double narrationSpeed;
  final bool isNarrating;
  final String? activeNarrationTitle;
  final int? activeNarrationDay;
  final double narrationProgress;
  final String narrationSection;
  final int narrationElapsedSeconds;
  final int narrationTotalSeconds;
  final int? sleepTimerMinutes;
  final int? sleepSecondsLeft;

  const AudioState({
    this.currentSoundscape,
    this.isPlaying = false,
    this.isSynthesizing = false,
    this.volume = 0.45,
    this.narrationSpeed = 1.0,
    this.isNarrating = false,
    this.activeNarrationTitle,
    this.activeNarrationDay,
    this.narrationProgress = 0.0,
    this.narrationSection = 'Key Scripture',
    this.narrationElapsedSeconds = 0,
    this.narrationTotalSeconds = 120,
    this.sleepTimerMinutes,
    this.sleepSecondsLeft,
  });

  AudioState copyWith({
    AmbientSoundscape? currentSoundscape,
    bool clearSoundscape = false,
    bool? isPlaying,
    bool? isSynthesizing,
    double? volume,
    double? narrationSpeed,
    bool? isNarrating,
    String? activeNarrationTitle,
    int? activeNarrationDay,
    bool clearNarrationTitle = false,
    double? narrationProgress,
    String? narrationSection,
    int? narrationElapsedSeconds,
    int? narrationTotalSeconds,
    int? sleepTimerMinutes,
    int? sleepSecondsLeft,
    bool clearSleepTimer = false,
  }) {
    return AudioState(
      currentSoundscape: clearSoundscape
          ? null
          : (currentSoundscape ?? this.currentSoundscape),
      isPlaying: isPlaying ?? this.isPlaying,
      isSynthesizing: isSynthesizing ?? this.isSynthesizing,
      volume: volume ?? this.volume,
      narrationSpeed: narrationSpeed ?? this.narrationSpeed,
      isNarrating: isNarrating ?? this.isNarrating,
      activeNarrationTitle: clearNarrationTitle
          ? null
          : (activeNarrationTitle ?? this.activeNarrationTitle),
      activeNarrationDay: clearNarrationTitle
          ? null
          : (activeNarrationDay ?? this.activeNarrationDay),
      narrationProgress: narrationProgress ?? this.narrationProgress,
      narrationSection: narrationSection ?? this.narrationSection,
      narrationElapsedSeconds:
          narrationElapsedSeconds ?? this.narrationElapsedSeconds,
      narrationTotalSeconds:
          narrationTotalSeconds ?? this.narrationTotalSeconds,
      sleepTimerMinutes: clearSleepTimer
          ? null
          : (sleepTimerMinutes ?? this.sleepTimerMinutes),
      sleepSecondsLeft: clearSleepTimer
          ? null
          : (sleepSecondsLeft ?? this.sleepSecondsLeft),
    );
  }
}

class AudioNotifier extends Notifier<AudioState> {
  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _chimePlayer = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  Timer? _sleepTimer;

  String _activeScript = '';
  int _ttsBaseOffset = 0;
  List<_ScriptSegment> _segments = const [];

  @override
  AudioState build() {
    _initPlayer();
    ref.onDispose(() {
      _sleepTimer?.cancel();
      _stopTtsSafely();
      _player.dispose();
      _chimePlayer.dispose();
    });
    return const AudioState();
  }

  Future<void> _initPlayer() async {
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.45);
      await _chimePlayer.setReleaseMode(ReleaseMode.stop);
      await _chimePlayer.setVolume(0.60);
    } catch (e) {
      debugPrint('AudioPlayer init note: $e');
    }
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.48);
      await _tts.setPitch(0.98);
      await _tts.setVolume(0.95);

      _tts.setProgressHandler((String text, int start, int end, String word) {
        if (!state.isNarrating || _activeScript.isEmpty) return;
        final absoluteOffset = (_ttsBaseOffset + end).clamp(
          0,
          _activeScript.length,
        );
        final progress = (absoluteOffset / _activeScript.length).clamp(
          0.0,
          1.0,
        );
        final section = _sectionForOffset(absoluteOffset);
        final elapsed = (progress * state.narrationTotalSeconds).round();
        state = state.copyWith(
          narrationProgress: progress,
          narrationSection: section,
          narrationElapsedSeconds: elapsed,
        );
      });

      _tts.setCompletionHandler(() {
        if (!state.isNarrating) return;
        playSacredChime();
        state = state.copyWith(
          isNarrating: false,
          narrationProgress: 1.0,
          narrationSection: 'Completed · Amen',
          narrationElapsedSeconds: state.narrationTotalSeconds,
        );
      });
    } catch (e) {
      debugPrint('FlutterTts init note: $e');
    }
  }

  String _sectionForOffset(int charOffset) {
    if (_segments.isEmpty) return state.narrationSection;
    var current = _segments.first.label;
    for (final seg in _segments) {
      if (charOffset >= seg.startOffset) {
        current = seg.label;
      } else {
        break;
      }
    }
    return current;
  }

  int _estimateDurationSeconds(String script, double speed) {
    final words = script.trim().split(RegExp(r'\s+')).length;
    final wordsPerSecond = (150.0 / 60.0) * speed;
    return (words / wordsPerSecond).round().clamp(15, 600);
  }

  Future<void> _speakFromOffset(int offset) async {
    if (_activeScript.isEmpty) return;
    final clamped = offset.clamp(0, _activeScript.length);
    // Snap to start of nearest word so TTS never begins mid-word.
    var snapped = clamped;
    if (snapped > 0 && snapped < _activeScript.length) {
      final prevSpace = _activeScript.lastIndexOf(' ', snapped);
      if (prevSpace != -1) snapped = prevSpace + 1;
    }
    _ttsBaseOffset = snapped;
    final remaining = _activeScript.substring(snapped).trim();
    if (remaining.isEmpty) return;
    try {
      await _tts.stop();
      final rate = (0.48 * state.narrationSpeed).clamp(0.25, 0.95);
      await _tts.setSpeechRate(rate);
      await _tts.speak(remaining);
    } catch (e) {
      debugPrint('FlutterTts speak note: $e');
    }
  }

  Future<void> _stopTtsSafely() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('FlutterTts stop note: $e');
    }
  }

  void _prepareDevotionalScript(int dayNumber) {
    final dev = getDevotionalForDay(dayNumber);
    final translation = ref.read(appStateProvider).preferredTranslation;
    final verseText = getLocalizedVerseText(
      dev.keyVerse.reference,
      dev.keyVerse.text,
      translation,
    );
    final declarationsText = dev.declarations
        .take(3)
        .map((d) => d.text)
        .join(' ');

    final buf = StringBuffer();
    final segs = <_ScriptSegment>[];

    segs.add(_ScriptSegment(buf.length, 'Key Scripture'));
    buf.write(
      'Day ${dev.dayNumber}. ${dev.title}. '
      'Key scripture from ${dev.keyVerse.reference}. $verseText ',
    );

    segs.add(_ScriptSegment(buf.length, 'Exposition & Reflection'));
    buf.write(
      '${dev.reflection.intro} ${dev.reflection.paragraphs.join(' ')} '
      '${dev.reflection.closingThought} ',
    );

    segs.add(_ScriptSegment(buf.length, 'Closing Prayer'));
    buf.write('Let us pray. ${dev.prayer.text} ');

    segs.add(_ScriptSegment(buf.length, 'Speak Life Declarations'));
    buf.write('Speak life declarations. $declarationsText');

    _activeScript = buf.toString();
    _segments = segs;
  }

  /// Plays a crystalline harmonic chime synthesized in a background isolate.
  Future<void> playSacredChime() async {
    try {
      final wavBytes = await SoundscapeSynthesizer.getSacredChimeWavAsync();
      await _chimePlayer.stop();
      await _chimePlayer.play(BytesSource(wavBytes, mimeType: 'audio/wav'));
    } catch (e) {
      debugPrint('Chime playback note: $e');
    }
  }

  Future<void> toggleSoundscape(AmbientSoundscape soundscape) async {
    if (state.currentSoundscape?.id == soundscape.id && state.isPlaying) {
      await stopSoundscape();
    } else {
      await playSoundscape(soundscape);
    }
  }

  Future<void> playSoundscapeById(String id) async {
    if (id == 'none') {
      await stopSoundscape();
      return;
    }
    final match = soundscapesList.firstWhere(
      (s) => s.id == id,
      orElse: () => soundscapesList.first,
    );
    await playSoundscape(match);
  }

  Future<void> playSoundscape(AmbientSoundscape soundscape) async {
    state = state.copyWith(
      currentSoundscape: soundscape,
      isPlaying: true,
      isSynthesizing: true,
    );
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(state.volume);
      // Synthesize 8s PCM WAV in a background Dart Isolate (`Isolate.run`)
      final wavBytes = await SoundscapeSynthesizer.getWavBytesAsync(
        soundscape.id,
      );
      state = state.copyWith(isSynthesizing: false);
      await _player.play(BytesSource(wavBytes, mimeType: 'audio/wav'));
    } catch (e) {
      state = state.copyWith(isSynthesizing: false);
      debugPrint('Error playing synthesized soundscape: $e');
    }
  }

  Future<void> pauseSoundscape() async {
    try {
      await _player.pause();
    } catch (e) {
      debugPrint('Error pausing soundscape: $e');
    }
    state = state.copyWith(isPlaying: false);
  }

  Future<void> stopSoundscape() async {
    _sleepTimer?.cancel();
    await _stopTtsSafely();
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('Error stopping soundscape: $e');
    }
    state = state.copyWith(
      clearSoundscape: true,
      isPlaying: false,
      isSynthesizing: false,
      isNarrating: false,
      narrationProgress: 0.0,
      narrationElapsedSeconds: 0,
      clearNarrationTitle: true,
      clearSleepTimer: true,
    );
  }

  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    state = state.copyWith(volume: clamped);
    try {
      await _player.setVolume(clamped);
    } catch (e) {
      debugPrint('Error setting volume: $e');
    }
  }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    state = state.copyWith(
      sleepTimerMinutes: minutes,
      sleepSecondsLeft: minutes * 60,
    );
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.sleepSecondsLeft;
      if (left == null || left <= 1) {
        stopSoundscape();
      } else {
        state = state.copyWith(sleepSecondsLeft: left - 1);
      }
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    state = state.copyWith(clearSleepTimer: true);
  }

  void toggleDevotionalNarration({
    required int dayNumber,
    required String title,
  }) {
    if (state.activeNarrationDay == dayNumber && state.isNarrating) {
      _stopTtsSafely();
      state = state.copyWith(
        isNarrating: false,
        clearNarrationTitle: true,
      );
      stopSoundscape();
    } else {
      if (!state.isPlaying) {
        playSoundscapeById('heavenly_pad');
      }
      _prepareDevotionalScript(dayNumber);
      final totalSeconds = _estimateDurationSeconds(
        _activeScript,
        state.narrationSpeed,
      );
      final resetProgress =
          state.activeNarrationDay != dayNumber || state.narrationProgress >= 1.0;
      final startProgress = resetProgress ? 0.0 : state.narrationProgress;
      final startOffset = (startProgress * _activeScript.length).round();

      state = state.copyWith(
        isNarrating: true,
        activeNarrationDay: dayNumber,
        activeNarrationTitle: "Day $dayNumber · $title",
        narrationProgress: startProgress,
        narrationElapsedSeconds: (startProgress * totalSeconds).round(),
        narrationTotalSeconds: totalSeconds,
        narrationSection: _sectionForOffset(startOffset),
      );
      _speakFromOffset(startOffset);
    }
  }

  void seekNarration(double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    final charOffset = (clamped * _activeScript.length).round();
    final section = _sectionForOffset(charOffset);
    state = state.copyWith(
      narrationProgress: clamped,
      narrationSection: section,
      narrationElapsedSeconds: (clamped * state.narrationTotalSeconds).round(),
    );
    if (state.isNarrating && _activeScript.isNotEmpty) {
      _speakFromOffset(charOffset);
    }
  }

  void toggleBedtimeStory(String title) {
    if (state.activeNarrationTitle == title && state.isNarrating) {
      _stopTtsSafely();
      state = state.copyWith(isNarrating: false, clearNarrationTitle: true);
    } else {
      if (!state.isPlaying) {
        playSoundscapeById('heavenly_pad');
      }
      _activeScript =
          'Be still, and know that I am God. Rest peacefully tonight in His presence. $title.';
      _segments = const [_ScriptSegment(0, 'Sacred Sleep Story')];
      final totalSeconds = _estimateDurationSeconds(
        _activeScript,
        state.narrationSpeed,
      );
      state = state.copyWith(
        isNarrating: true,
        activeNarrationTitle: title,
        narrationProgress: 0.0,
        narrationElapsedSeconds: 0,
        narrationTotalSeconds: totalSeconds,
        narrationSection: 'Sacred Sleep Story',
      );
      _speakFromOffset(0);
    }
  }

  void toggleNarration() {
    final next = !state.isNarrating;
    state = state.copyWith(isNarrating: next);
    if (next) {
      if (_activeScript.isEmpty && state.activeNarrationDay != null) {
        _prepareDevotionalScript(state.activeNarrationDay!);
      }
      final offset = (state.narrationProgress * _activeScript.length).round();
      _speakFromOffset(offset);
    } else {
      _stopTtsSafely();
    }
  }

  void setNarrationSpeed(double speed) {
    final totalSeconds = _activeScript.isEmpty
        ? state.narrationTotalSeconds
        : _estimateDurationSeconds(_activeScript, speed);
    state = state.copyWith(
      narrationSpeed: speed,
      narrationTotalSeconds: totalSeconds,
      narrationElapsedSeconds: (state.narrationProgress * totalSeconds).round(),
    );
    if (state.isNarrating && _activeScript.isNotEmpty) {
      final offset = (state.narrationProgress * _activeScript.length).round();
      _speakFromOffset(offset);
    } else {
      try {
        _tts.setSpeechRate((0.48 * speed).clamp(0.25, 0.95));
      } catch (_) {}
    }
  }

  void cycleNarrationSpeed() {
    const speeds = [0.85, 1.0, 1.15, 1.25];
    final idx = speeds.indexOf(state.narrationSpeed);
    final nextSpeed = speeds[(idx + 1) % speeds.length];
    setNarrationSpeed(nextSpeed);
  }
}

final audioProvider = NotifierProvider<AudioNotifier, AudioState>(
  AudioNotifier.new,
);
