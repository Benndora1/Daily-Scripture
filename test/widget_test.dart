import 'dart:convert';

import 'package:daily_devotional_app/core/audio/soundscape_synthesizer.dart';
import 'package:daily_devotional_app/core/constants/bible_translations.dart';
import 'package:daily_devotional_app/main.dart';
import 'package:daily_devotional_app/providers/app_state_provider.dart';
import 'package:daily_devotional_app/providers/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('App displays the devotional navigation and core features', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const DailyDevotionalApp(),
      ),
    );

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Prayer'), findsOneWidget);
    expect(find.text('Sanctuary'), findsOneWidget);
    expect(find.text('Series'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  test('New users start at zero stats and real streak tracks consecutive days', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final initial = container.read(appStateProvider);
    expect(initial.streak, 0);
    expect(initial.longestStreak, 0);
    expect(initial.completedDevotionals, isEmpty);
    expect(initial.manifestedDecrees, 0);
    expect(initial.totalMeditationMinutes, 0);

    final notifier = container.read(appStateProvider.notifier);

    // Day 1 completion -> streak 1
    notifier.toggleDevotionalCompletion(1, now: DateTime(2026, 6, 10));
    expect(container.read(appStateProvider).streak, 1);
    expect(container.read(appStateProvider).longestStreak, 1);
    expect(container.read(appStateProvider).lastCompletedDate, '2026-06-10');

    // Consecutive day -> streak 2
    notifier.toggleDevotionalCompletion(2, now: DateTime(2026, 6, 11));
    expect(container.read(appStateProvider).streak, 2);
    expect(container.read(appStateProvider).longestStreak, 2);

    // Gap of 3 days -> streak resets to 1, longestStreak remains 2
    notifier.toggleDevotionalCompletion(5, now: DateTime(2026, 6, 14));
    expect(container.read(appStateProvider).streak, 1);
    expect(container.read(appStateProvider).longestStreak, 2);

    // Leap year day 366 is supported
    notifier.setSelectedDay(366);
    expect(container.read(appStateProvider).selectedDay, 366);
  });

  test('Synchronous startup hydration preserves saved preferences', () async {
    final saved = jsonEncode({
      'streak': 3,
      'longestStreak': 5,
      'lastCompletedDate': DateTime.now().toIso8601String().substring(0, 10),
      'completedDevotionals': [1, 2, 3],
      'manifestedDecrees': 9,
      'totalMeditationMinutes': 20,
      'preferredTranslation': 'KJV',
    });
    SharedPreferences.setMockInitialValues({
      'daily_devotional_app_state_v1': saved,
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final hydrated = container.read(appStateProvider);
    expect(hydrated.streak, 3);
    expect(hydrated.longestStreak, 5);
    expect(hydrated.completedDevotionals, [1, 2, 3]);
    expect(hydrated.manifestedDecrees, 9);
    expect(hydrated.totalMeditationMinutes, 20);
    expect(hydrated.preferredTranslation, BibleTranslation.kjv);
  });

  test('Bible translation lookup returns distinct text and normalizes dashes', () {
    final niv = getLocalizedVerseText(
      'Philippians 4:6-7',
      'fallback',
      BibleTranslation.niv,
    );
    final kjv = getLocalizedVerseText(
      'Philippians 4:6–7',
      'fallback',
      BibleTranslation.kjv,
    );
    expect(niv, isNot('fallback'));
    expect(kjv, isNot('fallback'));
    expect(niv, isNot(equals(kjv)));
  });

  test('Background Isolate audio synthesis produces valid 16-bit PCM WAV headers', () async {
    final wav = await SoundscapeSynthesizer.getWavBytesAsync('heavenly_pad');
    expect(wav.length, greaterThan(44));
    expect(String.fromCharCodes(wav.sublist(0, 4)), equals('RIFF'));
    expect(String.fromCharCodes(wav.sublist(8, 12)), equals('WAVE'));

    final chime = await SoundscapeSynthesizer.getSacredChimeWavAsync();
    expect(chime.length, greaterThan(44));
    expect(String.fromCharCodes(chime.sublist(0, 4)), equals('RIFF'));
  });
}
