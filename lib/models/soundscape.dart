import 'package:flutter/material.dart';

class AmbientSoundscape {
  final String id;
  final String name;
  final String subtitle;
  final String description;
  final IconData icon;
  final String emoji;
  final Color glowColor;
  final String audioAsset;

  const AmbientSoundscape({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.icon,
    this.emoji = '🎵',
    required this.glowColor,
    required this.audioAsset,
  });
}
