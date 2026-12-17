import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_request.dart';

final defaultPrayers = [
  PrayerRequest(
    id: "prayer-1",
    title: "Guidance in my daily purpose & career steps",
    notes: "Asking God for wisdom and open doors aligned with His calling.",
    category: PrayerCategory.guidance,
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
    prayedCount: 7,
    isAnswered: false,
  ),
  PrayerRequest(
    id: "prayer-2",
    title: "Peace, health and protection over my family",
    notes:
        "Covering my loved ones under the shadow of the Almighty (Psalm 91).",
    category: PrayerCategory.family,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    prayedCount: 14,
    isAnswered: false,
  ),
  PrayerRequest(
    id: "prayer-3",
    title: "Surrendering anxiety during difficult decision",
    notes: "Trusting God with the timing and waiting in peace.",
    category: PrayerCategory.personal,
    createdAt: DateTime.now().subtract(const Duration(days: 14)),
    prayedCount: 10,
    isAnswered: true,
    answeredAt: DateTime.now().subtract(const Duration(days: 2)),
    testimonyNote:
        "God gave supernatural clarity and peace that silenced all my worry!",
  ),
];

class PrayerWallState {
  final List<PrayerRequest> prayers;
  final PrayerCategory? selectedCategory;
  final bool showTestimoniesOnly;

  const PrayerWallState({
    required this.prayers,
    this.selectedCategory,
    this.showTestimoniesOnly = false,
  });

  List<PrayerRequest> get activePrayers =>
      prayers.where((p) => !p.isAnswered).toList();
  List<PrayerRequest> get answeredTestimonies =>
      prayers.where((p) => p.isAnswered).toList();

  List<PrayerRequest> get filteredPrayers {
    var list = showTestimoniesOnly ? answeredTestimonies : activePrayers;
    if (selectedCategory != null) {
      list = list.where((p) => p.category == selectedCategory).toList();
    }
    return list;
  }

  PrayerWallState copyWith({
    List<PrayerRequest>? prayers,
    PrayerCategory? selectedCategory,
    bool? clearCategory,
    bool? showTestimoniesOnly,
  }) {
    return PrayerWallState(
      prayers: prayers ?? this.prayers,
      selectedCategory: clearCategory == true
          ? null
          : (selectedCategory ?? this.selectedCategory),
      showTestimoniesOnly: showTestimoniesOnly ?? this.showTestimoniesOnly,
    );
  }
}

class PrayerWallNotifier extends Notifier<PrayerWallState> {
  @override
  PrayerWallState build() {
    _loadFromPrefs();
    return PrayerWallState(prayers: defaultPrayers);
  }

  static const _prefsKey = 'daily_devotional_prayers_v1';

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        final list = (jsonDecode(raw) as List)
            .map((item) => PrayerRequest.fromJson(item as Map<String, dynamic>))
            .toList();
        if (list.isNotEmpty) {
          state = state.copyWith(prayers: list);
        }
      }
    } catch (e) {
      debugPrint('Error loading prayers: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = state.prayers.map((p) => p.toJson()).toList();
      await prefs.setString(_prefsKey, jsonEncode(list));
    } catch (e) {
      debugPrint('Error saving prayers: $e');
    }
  }

  void addPrayer({
    required String title,
    String? notes,
    required PrayerCategory category,
  }) {
    final newPrayer = PrayerRequest(
      id: 'prayer_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      notes: notes,
      category: category,
      createdAt: DateTime.now(),
      prayedCount: 1,
    );
    state = state.copyWith(prayers: [newPrayer, ...state.prayers]);
    _saveToPrefs();
  }

  void incrementPrayed(String id) {
    final updated = state.prayers.map((p) {
      if (p.id == id) {
        return p.copyWith(
          prayedCount: p.prayedCount + 1,
          lastPrayedAt: DateTime.now(),
        );
      }
      return p;
    }).toList();
    state = state.copyWith(prayers: updated);
    _saveToPrefs();
  }

  void markAnswered(String id, String testimonyNote) {
    final updated = state.prayers.map((p) {
      if (p.id == id) {
        return p.copyWith(
          isAnswered: true,
          answeredAt: DateTime.now(),
          testimonyNote: testimonyNote.trim().isNotEmpty
              ? testimonyNote.trim()
              : "Praise God! This prayer has been answered.",
        );
      }
      return p;
    }).toList();
    state = state.copyWith(prayers: updated);
    _saveToPrefs();
  }

  void deletePrayer(String id) {
    final updated = state.prayers.where((p) => p.id != id).toList();
    state = state.copyWith(prayers: updated);
    _saveToPrefs();
  }

  void selectCategory(PrayerCategory? category) {
    if (state.selectedCategory == category) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void toggleViewMode(bool testimonies) {
    state = state.copyWith(showTestimoniesOnly: testimonies);
  }
}

final prayerWallProvider =
    NotifierProvider<PrayerWallNotifier, PrayerWallState>(
      PrayerWallNotifier.new,
    );
