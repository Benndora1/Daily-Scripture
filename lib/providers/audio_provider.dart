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
  Timer? _narrationTimer;

  @override
  AudioState build() {
    _initPlayer();
    ref.onDispose(() {
      _sleepTimer?.cancel();
      _narrationTimer?.cancel();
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
    } catch (e) {
      debugPrint('FlutterTts init note: $e');
    }
  }

  Future<void> _speakTtsSafely(String text) async {
    try {
      await _tts.stop();
      final rate = (0.48 * state.narrationSpeed).clamp(0.25, 0.95);
      await _tts.setSpeechRate(rate);
      await _tts.speak(text);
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

  String _buildDevotionalNarrationScript(int dayNumber) {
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
    return 'Day ${dev.dayNumber}. ${dev.title}. '
        'Key scripture from ${dev.keyVerse.reference}. $verseText '
        '${dev.reflection.intro} ${dev.reflection.paragraphs.join(' ')} '
        '${dev.reflection.closingThought} '
        'Let us pray. ${dev.prayer.text} '
        'Speak life declarations. $declarationsText';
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
    _narrationTimer?.cancel();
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

  void _startNarrationCadenceTimer() {
    _narrationTimer?.cancel();
    _narrationTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!state.isNarrating) {
        timer.cancel();
        return;
      }
      final step = (0.5 * state.narrationSpeed) / state.narrationTotalSeconds;
      final nextProgress = (state.narrationProgress + step).clamp(0.0, 1.0);
      final elapsed = (nextProgress * state.narrationTotalSeconds).round();

      String section = 'Key Scripture';
      if (nextProgress >= 0.78) {
        section = 'Speak Life Declarations';
      } else if (nextProgress >= 0.60) {
        section = 'Closing Prayer';
      } else if (nextProgress >= 0.18) {
        section = 'Exposition & Reflection';
      }

      if (nextProgress >= 1.0) {
        timer.cancel();
        playSacredChime();
        state = state.copyWith(
          isNarrating: false,
          narrationProgress: 1.0,
          narrationSection: 'Completed · Amen',
          narrationElapsedSeconds: state.narrationTotalSeconds,
        );
      } else {
        state = state.copyWith(
          narrationProgress: nextProgress,
          narrationSection: section,
          narrationElapsedSeconds: elapsed,
        );
      }
    });
  }

  void toggleDevotionalNarration({
    required int dayNumber,
    required String title,
  }) {
    if (state.activeNarrationDay == dayNumber && state.isNarrating) {
      _narrationTimer?.cancel();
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
      final resetProgress =
          state.activeNarrationDay != dayNumber || state.narrationProgress >= 1.0;
      state = state.copyWith(
        isNarrating: true,
        activeNarrationDay: dayNumber,
        activeNarrationTitle: "Day $dayNumber · $title",
        narrationProgress: resetProgress ? 0.0 : state.narrationProgress,
        narrationElapsedSeconds:
            resetProgress ? 0 : state.narrationElapsedSeconds,
        narrationSection: resetProgress ? 'Key Scripture' : state.narrationSection,
      );
      _speakTtsSafely(_buildDevotionalNarrationScript(dayNumber));
      _startNarrationCadenceTimer();
    }
  }

  void seekNarration(double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    String section = 'Key Scripture';
    if (clamped >= 0.78) {
      section = 'Speak Life Declarations';
    } else if (clamped >= 0.60) {
      section = 'Closing Prayer';
    } else if (clamped >= 0.18) {
      section = 'Exposition & Reflection';
    }
    state = state.copyWith(
      narrationProgress: clamped,
      narrationSection: section,
      narrationElapsedSeconds: (clamped * state.narrationTotalSeconds).round(),
    );
  }

  void toggleBedtimeStory(String title) {
    if (state.activeNarrationTitle == title && state.isNarrating) {
      _narrationTimer?.cancel();
      _stopTtsSafely();
      state = state.copyWith(isNarrating: false, clearNarrationTitle: true);
    } else {
      if (!state.isPlaying) {
        playSoundscapeById('heavenly_pad');
      }
      state = state.copyWith(
        isNarrating: true,
        activeNarrationTitle: title,
        narrationProgress: 0.0,
        narrationSection: 'Sacred Sleep Story',
      );
      _speakTtsSafely(
        'Be still, and know that I am God. Rest peacefully tonight in His presence. $title.',
      );
      _startNarrationCadenceTimer();
    }
  }

  void toggleNarration() {
    final next = !state.isNarrating;
    state = state.copyWith(isNarrating: next);
    if (next) {
      if (state.activeNarrationDay != null) {
        _speakTtsSafely(_buildDevotionalNarrationScript(state.activeNarrationDay!));
      }
      _startNarrationCadenceTimer();
    } else {
      _narrationTimer?.cancel();
      _stopTtsSafely();
    }
  }

  void setNarrationSpeed(double speed) {
    state = state.copyWith(narrationSpeed: speed);
    try {
      _tts.setSpeechRate((0.48 * speed).clamp(0.25, 0.95));
    } catch (_) {}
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
