import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/bible_translations.dart';
import '../models/gratitude_entry.dart';

int _todayDayOfYear() {
  try {
    return int.parse(DateFormat("D").format(DateTime.now()));
  } catch (_) {
    final now = DateTime.now();
    return now.difference(DateTime(now.year, 1, 1)).inDays + 1;
  }
}

class AppState {
  final int selectedDay;
  final int streak;
  final int longestStreak;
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

  const AppState({
    required this.selectedDay,
    this.streak = 7,
    this.longestStreak = 14,
    this.completedDevotionals = const [1],
    this.bookmarkedDevotionals = const [],
    this.favoriteDeclarations = const {},
    this.devotionalNotes = const {},
    this.spokenDeclarations = const {},
    this.selectedThemeId = 'obsidian_gold',
    this.preferredTranslation = BibleTranslation.niv,
    this.dailyRhythm = 'morning',
    this.gratitudeEntries = const [],
    this.manifestedDecrees = 12,
    this.totalMeditationMinutes = 45,
    this.unlockedPacks = const ['panic_to_peace'],
    this.isPremium = false,
    this.offlineDownloaded = false,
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
  }) {
    return AppState(
      selectedDay: selectedDay ?? this.selectedDay,
      streak: streak ?? this.streak,
      longestStreak: longestStreak ?? this.longestStreak,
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
    );
  }
}

class AppStateNotifier extends Notifier<AppState> {
  @override
  AppState build() {
    _loadFromPrefs();
    return AppState(selectedDay: _todayDayOfYear());
  }

  static const _prefsKey = 'daily_devotional_app_state_v1';

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;

        final completed =
            (data['completedDevotionals'] as List?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            [1];

        final bookmarks =
            (data['bookmarkedDevotionals'] as List?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            [];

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
            [];

        state = state.copyWith(
          streak: (data['streak'] as num?)?.toInt() ?? 7,
          longestStreak: (data['longestStreak'] as num?)?.toInt() ?? 14,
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
          manifestedDecrees: (data['manifestedDecrees'] as num?)?.toInt() ?? 12,
          totalMeditationMinutes:
              (data['totalMeditationMinutes'] as num?)?.toInt() ?? 45,
          unlockedPacks:
              (data['unlockedPacks'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              ['panic_to_peace'],
          isPremium: data['isPremium'] as bool? ?? false,
          offlineDownloaded: data['offlineDownloaded'] as bool? ?? false,
        );
      }
    } catch (e) {
      debugPrint('Error loading app state: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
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
      };
      await prefs.setString(_prefsKey, jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving app state: $e');
    }
  }

  void setSelectedDay(int day) {
    state = state.copyWith(selectedDay: day.clamp(1, 365));
  }

  void toggleDevotionalCompletion(int dayNumber) {
    final list = List<int>.from(state.completedDevotionals);
    if (list.contains(dayNumber)) {
      list.remove(dayNumber);
    } else {
      list.add(dayNumber);
    }
    state = state.copyWith(completedDevotionals: list);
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
}

final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
