import 'package:flutter/material.dart';

class AppThemeOption {
  final String id;
  final String name;
  final String description;
  final List<Color> gradient;
  final Color primaryAccent;
  final Color cardBackground;
  final bool isPremium;

  const AppThemeOption({
    required this.id,
    required this.name,
    required this.description,
    required this.gradient,
    required this.primaryAccent,
    required this.cardBackground,
    this.isPremium = false,
  });
}

class AppThemes {
  static const obsidianGold = AppThemeOption(
    id: 'obsidian_gold',
    name: 'Obsidian & Gold',
    description: 'Deep sacred sanctuary with refined antique gold glow',
    gradient: [Color(0xFF090A0E), Color(0xFF131622), Color(0xFF07080B)],
    primaryAccent: Color(0xFFC8A45A),
    cardBackground: Color(0xFF141724),
    isPremium: false,
  );

  static const sacredDawn = AppThemeOption(
    id: 'sacred_dawn',
    name: 'Sacred Dawn',
    description: 'First light of morning grace with warm rose and amber tones',
    gradient: [Color(0xFF150F18), Color(0xFF24151D), Color(0xFF0E0B10)],
    primaryAccent: Color(0xFFE89E78),
    cardBackground: Color(0xFF1F1521),
    isPremium: false,
  );

  static const celestialMidnight = AppThemeOption(
    id: 'celestial_midnight',
    name: 'Celestial Midnight',
    description: 'Starlit contemplation beneath the heavens of Psalm 19',
    gradient: [Color(0xFF070B14), Color(0xFF0E1729), Color(0xFF060910)],
    primaryAccent: Color(0xFF7FA7F5),
    cardBackground: Color(0xFF111B30),
    isPremium: true,
  );

  static const oliveGrove = AppThemeOption(
    id: 'olive_grove',
    name: 'Olive Grove',
    description: 'Gethsemane stillness wrapped in peaceful sage & deep emerald',
    gradient: [Color(0xFF09120D), Color(0xFF112219), Color(0xFF060D09)],
    primaryAccent: Color(0xFF5DBB89),
    cardBackground: Color(0xFF13241C),
    isPremium: true,
  );

  static const royalAmethyst = AppThemeOption(
    id: 'royal_amethyst',
    name: 'Royal Amethyst',
    description: 'The majesty and glory of the King of Kings',
    gradient: [Color(0xFF120B1C), Color(0xFF221133), Color(0xFF0D0714)],
    primaryAccent: Color(0xFFB57EDC),
    cardBackground: Color(0xFF1C112B),
    isPremium: true,
  );

  static const desertSolitude = AppThemeOption(
    id: 'desert_solitude',
    name: 'Desert Solitude',
    description: 'Quiet communion in the wilderness of prayer',
    gradient: [Color(0xFF1A1209), Color(0xFF2C1E11), Color(0xFF120C06)],
    primaryAccent: Color(0xFFE09D4C),
    cardBackground: Color(0xFF24190F),
    isPremium: true,
  );

  static const List<AppThemeOption> allThemes = [
    obsidianGold,
    sacredDawn,
    celestialMidnight,
    oliveGrove,
    royalAmethyst,
    desertSolitude,
  ];

  static AppThemeOption getById(String id) {
    return allThemes.firstWhere(
      (t) => t.id == id,
      orElse: () => obsidianGold,
    );
  }
}
