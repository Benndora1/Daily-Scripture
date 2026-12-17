import 'package:flutter/material.dart';

class PackDay {
  final int day;
  final String title;
  final String scripture;
  final String scriptureRef;
  final String content;
  final String declaration;

  const PackDay({
    required this.day,
    required this.title,
    required this.scripture,
    required this.scriptureRef,
    required this.content,
    required this.declaration,
  });
}

class PremiumPack {
  final String id;
  final String title;
  final String subtitle;
  final int durationDays;
  final Color accentColor;
  final IconData icon;
  final String description;
  final List<PackDay> days;
  final bool isPremiumOnly;

  const PremiumPack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationDays,
    required this.accentColor,
    required this.icon,
    required this.description,
    required this.days,
    this.isPremiumOnly = true,
  });
}
