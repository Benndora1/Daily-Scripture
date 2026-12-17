import 'dart:convert';

import 'package:daily_devotional_app/core/audio/soundscape_synthesizer.dart';
import 'package:daily_devotional_app/core/constants/bible_translations.dart';
import 'package:daily_devotional_app/core/theme/app_theme.dart';
import 'package:daily_devotional_app/core/theme/theme_model.dart';
import 'package:daily_devotional_app/data/devotionals_data.dart';
import 'package:daily_devotional_app/main.dart';
import 'package:daily_devotional_app/providers/app_state_provider.dart';
import 'package:daily_devotional_app/providers/shared_preferences_provider.dart';
import 'package:daily_devotional_app/screens/devotional_reader_screen.dart';
import 'package:daily_devotional_app/screens/favorites_screen.dart';
import 'package:daily_devotional_app/screens/home_screen.dart';
import 'package:daily_devotional_app/screens/onboarding_screen.dart';
import 'package:daily_devotional_app/screens/packs_screen.dart';
import 'package:daily_devotional_app/screens/prayer_wall_screen.dart';
import 'package:daily_devotional_app/screens/profile_screen.dart';
import 'package:daily_devotional_app/screens/sanctuary_screen.dart';
import 'package:flutter/material.dart';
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
    SharedPreferences.setMockInitialValues({
      'daily_devotional_app_state_v1': jsonEncode({'onboardingCompleted': true}),
    });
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

  testWidgets('First launch shows 3-step onboarding and transitions to MainShell', (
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

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Today'), findsOneWidget);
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

  test('DST-safe date math handles spring-forward and fall-back transitions', () async {
    // 2026 US spring-forward: Mar 8 (23h day). Mar 7 -> Mar 8 -> Mar 9 must be 1 day each.
    final beforeSpring = DateTime(2026, 3, 7, 23, 30);
    final springDstDay = DateTime(2026, 3, 8, 23, 30);
    final afterSpring = DateTime(2026, 3, 9, 0, 15);
    expect(dayOfYearUtc(beforeSpring), 66);
    expect(dayOfYearUtc(springDstDay), 67);
    expect(dayOfYearUtc(afterSpring), 68);
    expect(calendarDaysBetween(beforeSpring, springDstDay), 1);
    expect(calendarDaysBetween(springDstDay, afterSpring), 1);

    // 2026 US fall-back: Nov 1 (25h day). Oct 31 -> Nov 1 -> Nov 2 must be 1 day each.
    final beforeFall = DateTime(2026, 10, 31, 22, 0);
    final fallDstDay = DateTime(2026, 11, 1, 22, 0);
    final afterFall = DateTime(2026, 11, 2, 1, 0);
    expect(dayOfYearUtc(beforeFall), 304);
    expect(dayOfYearUtc(fallDstDay), 305);
    expect(dayOfYearUtc(afterFall), 306);
    expect(calendarDaysBetween(beforeFall, fallDstDay), 1);
    expect(calendarDaysBetween(fallDstDay, afterFall), 1);

    // Verify streak increments seamlessly across spring-forward DST boundary.
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(appStateProvider.notifier);
    notifier.toggleDevotionalCompletion(66, now: beforeSpring);
    notifier.toggleDevotionalCompletion(67, now: springDstDay);
    notifier.toggleDevotionalCompletion(68, now: afterSpring);
    expect(container.read(appStateProvider).streak, 3);
    expect(container.read(appStateProvider).longestStreak, 3);
  });

  test('Un-completing today rolls back streak only when no other devotional remains today', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(appStateProvider.notifier);
    final day1 = DateTime(2026, 7, 1);
    final day2 = DateTime(2026, 7, 2);

    // Complete day 1 -> streak 1
    notifier.toggleDevotionalCompletion(1, now: day1);
    expect(container.read(appStateProvider).streak, 1);
    expect(container.read(appStateProvider).lastCompletedDate, '2026-07-01');

    // Complete two devotionals on day 2 -> streak 2
    notifier.toggleDevotionalCompletion(2, now: day2);
    notifier.toggleDevotionalCompletion(3, now: day2);
    expect(container.read(appStateProvider).streak, 2);
    expect(container.read(appStateProvider).longestStreak, 2);
    expect(container.read(appStateProvider).lastCompletedDate, '2026-07-02');

    // Un-ticking one still leaves day 2 completed -> streak stays 2
    notifier.toggleDevotionalCompletion(3, now: day2);
    expect(container.read(appStateProvider).streak, 2);
    expect(container.read(appStateProvider).lastCompletedDate, '2026-07-02');

    // Un-ticking the last devotional from day 2 -> rolls back to day 1 snapshot
    notifier.toggleDevotionalCompletion(2, now: day2);
    expect(container.read(appStateProvider).streak, 1);
    expect(container.read(appStateProvider).longestStreak, 1);
    expect(container.read(appStateProvider).lastCompletedDate, '2026-07-01');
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

  testWidgets('All main screens survive 1.3x system text scaling without overflow', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final theme = AppTheme.getTheme(AppThemes.getById('obsidian_gold'));

    final screens = <String, Widget>{
      'OnboardingScreen': const OnboardingScreen(),
      'HomeScreen': const HomeScreen(),
      'PrayerWallScreen': const PrayerWallScreen(),
      'SanctuaryScreen': const SanctuaryScreen(),
      'PacksScreen': const PacksScreen(),
      'FavoritesScreen': const FavoritesScreen(),
      'ProfileScreen': const ProfileScreen(),
      'DevotionalReaderScreen': DevotionalReaderScreen(
        devotional: getDevotionalForDay(1),
      ),
    };

    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final allFailures = <String>[];
    for (final entry in screens.entries) {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        errors.add(details);
      };
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: MaterialApp(
              theme: theme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.3),
                ),
                child: child!,
              ),
              home: entry.value,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
      } finally {
        FlutterError.onError = oldHandler;
      }

      final overflowErrors = errors
          .where((e) => e.exceptionAsString().contains('overflowed'))
          .toList();
      if (overflowErrors.isNotEmpty) {
        final locs = overflowErrors.map((e) {
          final m = RegExp(r'lib/[^\s\n]+:\d+:\d+').firstMatch(e.toString());
          return m?.group(0) ?? e.exceptionAsString();
        }).toSet();
        allFailures.add('${entry.key}: ${locs.join(", ")}');
      }
    }
    expect(allFailures, isEmpty, reason: allFailures.join('\n'));
  });
}
