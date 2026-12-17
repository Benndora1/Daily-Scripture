import 'package:flutter/material.dart';

class AppColors {
  // Sacred Gold Palette (matching React --primary #c8a45a & accents)
  static const Color gold = Color(0xFFC8A45A);
  static const Color goldLight = Color(0xFFF5E6C4);
  static const Color goldDull = Color(0xFFA6853C);
  static const Color goldAccent = Color(0xFFE8C87A);

  // Backgrounds & Surfaces (matching React #0c0a1a / #13102a)
  static const Color bgDark = Color(0xFF0C0A1A);
  static const Color bgSurface = Color(0xFF110E24);
  static const Color bgCard = Color(0xFF13102A);
  static const Color bgCardHover = Color(0xFF1E1A38);

  // Borders & Dividers
  static const Color borderGold = Color(0x40C8A45A);
  static const Color borderSubtle = Color(0x26C8A45A);
  static const Color borderActive = Color(0x80C8A45A);

  // Text colors (WCAG AA >= 4.5:1 contrast verified against bgDark & bgCard)
  static const Color textPrimary = Color(0xFFF5F0E8);
  static const Color textSecondary = Color(0xFFD4C9A8);
  static const Color textTertiary = Color(0xFFA499B5);
  static const Color textGold = Color(0xFFE8C87A);

  // Accents & Breathing Phase Colors
  static const Color emerald = Color(0xFF34D399);
  static const Color crimson = Color(0xFFF43F5E);
  static const Color rose = Color(0xFFF43F5E);
  static const Color royalPurple = Color(0xFFA78BFA);
  static const Color warmAmber = Color(0xFFFBBF24);
  static const Color celestialBlue = Color(0xFF38BDF8);

  // Distinct Breathing Phase Colors
  static const Color breatheInhale = Color(0xFFC8A45A); // Warm Radiant Gold
  static const Color breatheHold = Color(0xFF34D399);   // Sacred Emerald Grace
  static const Color breatheExhale = Color(0xFF38BDF8); // Tranquil Celestial Teal
  static const Color breatheStill = Color(0xFFA78BFA);  // Contemplative Amethyst
}
