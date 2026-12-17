import 'package:flutter/material.dart';

class SoulCareVerse {
  final String text;
  final String reference;

  const SoulCareVerse({
    required this.text,
    required this.reference,
  });
}

class SoulCareMood {
  final String id;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<SoulCareVerse> verses;
  final String prayer;
  final String decree;

  const SoulCareMood({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.verses,
    required this.prayer,
    required this.decree,
  });
}
