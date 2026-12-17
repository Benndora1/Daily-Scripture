import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/bible_translations.dart';
import '../models/gratitude_entry.dart';
import 'shared_preferences_provider.dart';

/// Computes the 1-based day of the year using UTC calendar dates so daylight
/// saving time transitions (23-hour or 25-hour days) never cause off-by-one errors.
int dayOfYearUtc(DateTime date) {
  final utcDate = DateTime.utc(date.year, date.month, date.day);
  final utcStart = DateTime.utc(date.year, 1, 1);
  return utcDate.difference(utcStart).inDays + 1;
}

/// Returns the whole-day difference `later - earlier` using UTC midnight dates.
int calendarDaysBetween(DateTime earlier, DateTime later) {
  final utcEarlier = DateTime.utc(earlier.year, earlier.month, earlier.day);
  final utcLater = DateTime.utc(later.year, later.month, later.day);
  return utcLater.difference(utcEarlier).inDays;
}

int _dayOfYearFor(DateTime date) => dayOfYearUtc(date);

String _formatDateKey(DateTime date) {
  return DateFormat('yyyy-MM-dd').format(
    DateTime.utc(date.year, date.month, date.day),
  );
}

DateTime? _parseDateKey(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  } catch (_) {
    return null;
  }
}

class AppState {
  final int selectedDay;
  final int streak;
  final int longestStreak;
  final String? lastCompletedDate; // ISO 'yyyy-MM-dd'
  final int? previousStreak;
  final int? previousLongestStreak;
  final String? previousLastCompletedDate;
  final List<int> completedOnLastDate;
  final List<int> completedDevotionals;
  final List<int> bookmarkedDevotionals;
  final Map<int, List<int>> favoriteDeclarations; // dayOfYear -> declaration IDs
  final Map<int, String> devotionalNotes;
  final Map<int, List<int>> spokenDeclarations; // dayOfYear -> spoken IDs
  final String selectedThemeId;
  final BibleTranslation preferredTranslation;
  final String dailyRhythm; // 'morning' | 'evening'
  final List<GratitudeEntry> gratitudeEntries;
  final int manifestedDecrees;
  final int totalMeditationMinutes;
  final List<String> unlockedPacks;
  final bool isPremium;
  final bool offlineDownloaded;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool onboardingCompleted;

  const AppState({
    required this.selectedDay,
    this.streak = 0,
    this.longestStreak = 0,
    this.lastCompletedDate,
    this.previousStreak,
    this.previousLongestStreak,
    this.previousLastCompletedDate,
    this.completedOnLastDate = const [],
    this.completedDevotionals = const [],
    this.bookmarkedDevotionals = const [],
    this.favoriteDeclarations = const {},
    this.devotionalNotes = const {},
    this.spokenDeclarations = const {},
    this.selectedThemeId = 'obsidian_gold',
    this.preferredTranslation = BibleTranslation.niv,
    this.dailyRhythm = 'morning',
    this.gratitudeEntries = const [],
    this.manifestedDecrees = 0,
    this.totalMeditationMinutes = 0,
    this.unlockedPacks = const ['panic_to_peace'],
    this.isPremium = false,
    this.offlineDownloaded = false,
    this.reminderEnabled = false,
    this.reminderHour = 7,
    this.reminderMinute = 0,
    this.onboardingCompleted = false,
  });

  bool isDeclarationFavorite(int dayOfYear, int declarationId) {
    return favoriteDeclarations[dayOfYear]?.contains(declarationId) ?? false;
  }

  bool isDeclarationSpoken(int dayOfYear, int declarationId) {
    return spokenDeclarations[dayOfYear]?.contains(declarationId) ?? false;
  }

  int get totalFavoriteDeclarationsCount {
    return favoriteDeclarations.values.fold(0, (sum, list) => sum + list.length);
  }

  AppState copyWith({
    int? selectedDay,
    int? streak,
    int? longestStreak,
    String? lastCompletedDate,
    bool clearLastCompletedDate = false,
    int? previousStreak,
    int? previousLongestStreak,
    String? previousLastCompletedDate,
    bool clearPreviousStreakSnapshot = false,
    List<int>? completedOnLastDate,
    List<int>? completedDevotionals,
    List<int>? bookmarkedDevotionals,
    Map<int, List<int>>? favoriteDeclarations,
    Map<int, String>? devotionalNotes,
    Map<int, List<int>>? spokenDeclarations,
    String? selectedThemeId,
    BibleTranslation? preferredTranslation,
    String? dailyRhythm,
    List<GratitudeEntry>? gratitudeEntries,
    int? manifestedDecrees,
    int? totalMeditationMinutes,
    List<String>? unlockedPacks,
    bool? isPremium,
    bool? offlineDownloaded,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? onboardingCompleted,
  }) {
    return AppState(
      selectedDay: selectedDay ?? this.selectedDay,
      streak: streak ?? this.streak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastCompletedDate: clearLastCompletedDate
          ? null
          : (lastCompletedDate ?? this.lastCompletedDate),
      previousStreak: clearPreviousStreakSnapshot
          ? null
          : (previousStreak ?? this.previousStreak),
      previousLongestStreak: clearPreviousStreakSnapshot
          ? null
          : (previousLongestStreak ?? this.previousLongestStreak),
      previousLastCompletedDate: clearPreviousStreakSnapshot
          ? null
          : (previousLastCompletedDate ?? this.previousLastCompletedDate),
      completedOnLastDate: completedOnLastDate ?? this.completedOnLastDate,
      completedDevotionals: completedDevotionals ?? this.completedDevotionals,
      bookmarkedDevotionals:
          bookmarkedDevotionals ?? this.bookmarkedDevotionals,
      favoriteDeclarations: favoriteDeclarations ?? this.favoriteDeclarations,
      devotionalNotes: devotionalNotes ?? this.devotionalNotes,
      spokenDeclarations: spokenDeclarations ?? this.spokenDeclarations,
      selectedThemeId: selectedThemeId ?? this.selectedThemeId,
      preferredTranslation: preferredTranslation ?? this.preferredTranslation,
      dailyRhythm: dailyRhythm ?? this.dailyRhythm,
      gratitudeEntries: gratitudeEntries ?? this.gratitudeEntries,
      manifestedDecrees: manifestedDecrees ?? this.manifestedDecrees,
      totalMeditationMinutes:
          totalMeditationMinutes ?? this.totalMeditationMinutes,
      unlockedPacks: unlockedPacks ?? this.unlockedPacks,
      isPremium: isPremium ?? this.isPremium,
      offlineDownloaded: offlineDownloaded ?? this.offlineDownloaded,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

class AppStateNotifier extends Notifier<AppState> {
  static const _prefsKey = 'daily_devotional_app_state_v1';
  int _lastKnownToday = _dayOfYearFor(DateTime.now());

  @override
  AppState build() {
    final now = DateTime.now();
    _lastKnownToday = _dayOfYearFor(now);
    final prefs = ref.watch(sharedPreferencesProvider);
    final initial = AppState(selectedDay: _lastKnownToday);
    if (prefs == null) return initial;
    return _hydrateFromPrefs(prefs, initial, now);
  }

  AppState _hydrateFromPrefs(
    SharedPreferences prefs,
    AppState fallback,
    DateTime now,
  ) {
    try {
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return fallback;
      final data = jsonDecode(raw) as Map<String, dynamic>;

      final completed =
          (data['completedDevotionals'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[];

      final bookmarks =
          (data['bookmarkedDevotionals'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[];

      final favRaw =
          data['favoriteDeclarations'] as Map<String, dynamic>? ?? {};
      final favs = favRaw.map(
        (k, v) => MapEntry(
          int.tryParse(k) ?? 1,
          (v as List).map((id) => (id as num).toInt()).toList(),
        ),
      );

      final notesRaw = data['devotionalNotes'] as Map<String, dynamic>? ?? {};
      final notes = notesRaw.map(
        (k, v) => MapEntry(int.tryParse(k) ?? 1, v.toString()),
      );

      final spokenRaw =
          data['spokenDeclarations'] as Map<String, dynamic>? ?? {};
      final spoken = spokenRaw.map(
        (k, v) => MapEntry(
          int.tryParse(k) ?? 1,
          (v as List).map((id) => (id as num).toInt()).toList(),
        ),
      );

      final gratitudeList =
          (data['gratitudeEntries'] as List?)
              ?.map((g) => GratitudeEntry.fromJson(g as Map<String, dynamic>))
              .toList() ??
          const <GratitudeEntry>[];

      final savedStreak = (data['streak'] as num?)?.toInt() ?? 0;
      final savedLongest = (data['longestStreak'] as num?)?.toInt() ?? 0;
      final savedLastDate = data['lastCompletedDate'] as String?;

      // Reset active streak if more than 1 calendar day has elapsed since last completion.
      int effectiveStreak = savedStreak;
      final parsedLast = _parseDateKey(savedLastDate);
      if (parsedLast == null) {
        effectiveStreak = 0;
      } else {
        final dayGap = calendarDaysBetween(parsedLast, now);
        if (dayGap > 1) {
          effectiveStreak = 0;
        }
      }

      return fallback.copyWith(
        streak: effectiveStreak,
        longestStreak: savedLongest,
        lastCompletedDate: savedLastDate,
        previousStreak: (data['previousStreak'] as num?)?.toInt(),
        previousLongestStreak: (data['previousLongestStreak'] as num?)?.toInt(),
        previousLastCompletedDate: data['previousLastCompletedDate'] as String?,
        completedOnLastDate:
            (data['completedOnLastDate'] as List?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            const <int>[],
        completedDevotionals: completed,
        bookmarkedDevotionals: bookmarks,
        favoriteDeclarations: favs,
        devotionalNotes: notes,
        spokenDeclarations: spoken,
        selectedThemeId:
            data['selectedThemeId'] as String? ?? 'obsidian_gold',
        preferredTranslation: BibleTranslation.fromKey(
          data['preferredTranslation'] as String? ?? 'NIV',
        ),
        dailyRhythm: data['dailyRhythm'] as String? ?? 'morning',
        gratitudeEntries: gratitudeList,
        manifestedDecrees: (data['manifestedDecrees'] as num?)?.toInt() ?? 0,
        totalMeditationMinutes:
            (data['totalMeditationMinutes'] as num?)?.toInt() ?? 0,
        unlockedPacks:
            (data['unlockedPacks'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const ['panic_to_peace'],
        isPremium: data['isPremium'] as bool? ?? false,
        offlineDownloaded: data['offlineDownloaded'] as bool? ?? false,
        reminderEnabled: data['reminderEnabled'] as bool? ?? false,
        reminderHour: (data['reminderHour'] as num?)?.toInt() ?? 7,
        reminderMinute: (data['reminderMinute'] as num?)?.toInt() ?? 0,
        onboardingCompleted: data['onboardingCompleted'] as bool? ?? false,
      );
    } catch (e) {
      debugPrint('Error hydrating app state: $e');
      return fallback;
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs =
          ref.read(sharedPreferencesProvider) ??
          await SharedPreferences.getInstance();
      final notesMap = state.devotionalNotes.map(
        (k, v) => MapEntry(k.toString(), v),
      );
      final spokenMap = state.spokenDeclarations.map(
        (k, v) => MapEntry(k.toString(), v),
      );
      final favMap = state.favoriteDeclarations.map(
        (k, v) => MapEntry(k.toString(), v),
      );

      final data = {
        'streak': state.streak,
        'longestStreak': state.longestStreak,
        'lastCompletedDate': state.lastCompletedDate,
        'previousStreak': state.previousStreak,
        'previousLongestStreak': state.previousLongestStreak,
        'previousLastCompletedDate': state.previousLastCompletedDate,
        'completedOnLastDate': state.completedOnLastDate,
        'completedDevotionals': state.completedDevotionals,
        'bookmarkedDevotionals': state.bookmarkedDevotionals,
        'favoriteDeclarations': favMap,
        'devotionalNotes': notesMap,
        'spokenDeclarations': spokenMap,
        'selectedThemeId': state.selectedThemeId,
        'preferredTranslation': state.preferredTranslation.key,
        'dailyRhythm': state.dailyRhythm,
        'gratitudeEntries': state.gratitudeEntries
            .map((g) => g.toJson())
            .toList(),
        'manifestedDecrees': state.manifestedDecrees,
        'totalMeditationMinutes': state.totalMeditationMinutes,
        'unlockedPacks': state.unlockedPacks,
        'isPremium': state.isPremium,
        'offlineDownloaded': state.offlineDownloaded,
        'reminderEnabled': state.reminderEnabled,
        'reminderHour': state.reminderHour,
        'reminderMinute': state.reminderMinute,
        'onboardingCompleted': state.onboardingCompleted,
      };
      await prefs.setString(_prefsKey, jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving app state: $e');
    }
  }

  /// Advances [selectedDay] if the calendar rolled past midnight while the app
  /// remained open on the previous day.
  void syncTodayIfRolledOver([DateTime? nowOverride]) {
    final now = nowOverride ?? DateTime.now();
    final currentToday = _dayOfYearFor(now);
    if (currentToday != _lastKnownToday) {
      final wasViewingPreviousToday = state.selectedDay == _lastKnownToday;
      _lastKnownToday = currentToday;
      if (wasViewingPreviousToday) {
        state = state.copyWith(selectedDay: currentToday);
      }
    }
  }

  void setSelectedDay(int day) {
    state = state.copyWith(selectedDay: day.clamp(1, 366));
  }

  void toggleDevotionalCompletion(int dayNumber, {DateTime? now}) {
    final list = List<int>.from(state.completedDevotionals);
    final current = now ?? DateTime.now();
    final todayDate = DateTime.utc(current.year, current.month, current.day);
    final todayKey = _formatDateKey(todayDate);

    if (list.contains(dayNumber)) {
      list.remove(dayNumber);
      if (state.lastCompletedDate == todayKey &&
          state.completedOnLastDate.contains(dayNumber)) {
        final remainingToday = List<int>.from(state.completedOnLastDate)
          ..remove(dayNumber);
        if (remainingToday.isEmpty) {
          // Roll back streak to exact pre-today snapshot.
          state = state.copyWith(
            completedDevotionals: list,
            streak: state.previousStreak ?? 0,
            longestStreak: state.previousLongestStreak ?? state.longestStreak,
            lastCompletedDate: state.previousLastCompletedDate,
            clearLastCompletedDate: state.previousLastCompletedDate == null,
            clearPreviousStreakSnapshot: true,
            completedOnLastDate: const [],
          );
        } else {
          state = state.copyWith(
            completedDevotionals: list,
            completedOnLastDate: remainingToday,
          );
        }
      } else {
        state = state.copyWith(completedDevotionals: list);
      }
      _saveToPrefs();
      return;
    }

    list.add(dayNumber);

    if (state.lastCompletedDate == todayKey) {
      // Already completed a devotional today; keep snapshot & streak intact.
      final updatedToday = List<int>.from(state.completedOnLastDate);
      if (!updatedToday.contains(dayNumber)) {
        updatedToday.add(dayNumber);
      }
      final nextStreak = state.streak > 0 ? state.streak : 1;
      final nextLongest = nextStreak > state.longestStreak
          ? nextStreak
          : state.longestStreak;
      state = state.copyWith(
        completedDevotionals: list,
        streak: nextStreak,
        longestStreak: nextLongest,
        completedOnLastDate: updatedToday,
      );
      _saveToPrefs();
      return;
    }

    final prevDate = _parseDateKey(state.lastCompletedDate);
    int nextStreak;
    if (prevDate == null) {
      nextStreak = 1;
    } else {
      final gap = calendarDaysBetween(prevDate, todayDate);
      nextStreak = gap == 1 ? state.streak + 1 : 1;
    }

    final nextLongest = nextStreak > state.longestStreak
        ? nextStreak
        : state.longestStreak;

    state = state.copyWith(
      completedDevotionals: list,
      previousStreak: state.streak,
      previousLongestStreak: state.longestStreak,
      previousLastCompletedDate: state.lastCompletedDate,
      completedOnLastDate: [dayNumber],
      streak: nextStreak,
      longestStreak: nextLongest,
      lastCompletedDate: todayKey,
    );
    _saveToPrefs();
  }

  void toggleDevotionalBookmark(int dayNumber) {
    final list = List<int>.from(state.bookmarkedDevotionals);
    if (list.contains(dayNumber)) {
      list.remove(dayNumber);
    } else {
      list.add(dayNumber);
    }
    state = state.copyWith(bookmarkedDevotionals: list);
    _saveToPrefs();
  }

  void toggleFavoriteDeclaration(int dayOfYear, int declarationId) {
    final map = Map<int, List<int>>.from(state.favoriteDeclarations);
    final current = List<int>.from(map[dayOfYear] ?? []);
    if (current.contains(declarationId)) {
      current.remove(declarationId);
    } else {
      current.add(declarationId);
    }
    if (current.isEmpty) {
      map.remove(dayOfYear);
    } else {
      map[dayOfYear] = current;
    }
    state = state.copyWith(favoriteDeclarations: map);
    _saveToPrefs();
  }

  bool isDeclarationFavorite(int dayOfYear, int declarationId) {
    return state.isDeclarationFavorite(dayOfYear, declarationId);
  }

  void saveDevotionalNote(int dayNumber, String note) {
    final map = Map<int, String>.from(state.devotionalNotes);
    map[dayNumber] = note;
    state = state.copyWith(devotionalNotes: map);
    _saveToPrefs();
  }

  void markDeclarationSpoken(int dayOfYear, int declarationId) {
    final map = Map<int, List<int>>.from(state.spokenDeclarations);
    final current = List<int>.from(map[dayOfYear] ?? []);
    if (current.contains(declarationId)) {
      current.remove(declarationId);
      map[dayOfYear] = current;
      state = state.copyWith(spokenDeclarations: map);
    } else {
      current.add(declarationId);
      map[dayOfYear] = current;
      state = state.copyWith(
        spokenDeclarations: map,
        manifestedDecrees: state.manifestedDecrees + 1,
      );
    }
    _saveToPrefs();
  }

  void recordDecreeManifested() {
    state = state.copyWith(manifestedDecrees: state.manifestedDecrees + 1);
    _saveToPrefs();
  }

  void setTheme(String themeId) {
    state = state.copyWith(selectedThemeId: themeId);
    _saveToPrefs();
  }

  void setTranslation(BibleTranslation translation) {
    state = state.copyWith(preferredTranslation: translation);
    _saveToPrefs();
  }

  void setRhythm(String rhythm) {
    state = state.copyWith(dailyRhythm: rhythm);
    _saveToPrefs();
  }

  void addGratitudeEntry(List<String> items) {
    final entry = GratitudeEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      items: items.where((i) => i.trim().isNotEmpty).toList(),
    );
    state = state.copyWith(
      gratitudeEntries: [entry, ...state.gratitudeEntries],
    );
    _saveToPrefs();
  }

  void recordMeditation(int minutes) {
    state = state.copyWith(
      totalMeditationMinutes: state.totalMeditationMinutes + minutes,
    );
    _saveToPrefs();
  }

  void unlockPack(String packId) {
    if (!state.unlockedPacks.contains(packId)) {
      state = state.copyWith(unlockedPacks: [...state.unlockedPacks, packId]);
      _saveToPrefs();
    }
  }

  void setPremium(bool premium) {
    state = state.copyWith(isPremium: premium);
    _saveToPrefs();
  }

  void setOfflineDownloaded(bool downloaded) {
    state = state.copyWith(offlineDownloaded: downloaded);
    _saveToPrefs();
  }

  void setReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) {
    state = state.copyWith(
      reminderEnabled: enabled,
      reminderHour: hour.clamp(0, 23),
      reminderMinute: minute.clamp(0, 59),
    );
    _saveToPrefs();
  }

  void completeOnboarding() {
    state = state.copyWith(onboardingCompleted: true);
    _saveToPrefs();
  }
}

final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
