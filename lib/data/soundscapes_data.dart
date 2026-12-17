import 'package:flutter/material.dart';
import '../models/soundscape.dart';

const List<AmbientSoundscape> soundscapesList = [
  AmbientSoundscape(
    id: 'heavenly_pad',
    name: 'Heavenly Pad',
    subtitle: 'Warm ambient sanctuary chords',
    description: 'Warm Cmaj9 ambient synth pads resonant with holy stillness and contemplative peace.',
    icon: Icons.auto_awesome_outlined,
    emoji: '✨',
    glowColor: Color(0xFFC8A45A),
    audioAsset: 'synthesized://heavenly_pad',
  ),
  AmbientSoundscape(
    id: 'still_waters',
    name: 'Still Waters',
    subtitle: 'Gentle brook from Psalm 23',
    description: 'Gentle babbling brook over polished riverstones with meadow tranquility.',
    icon: Icons.water_drop_outlined,
    emoji: '🌊',
    glowColor: Color(0xFF38BDF8),
    audioAsset: 'synthesized://still_waters',
  ),
  AmbientSoundscape(
    id: 'gentle_rain',
    name: 'Gentle Rain',
    subtitle: 'Peaceful raindrops of renewal',
    description: 'Soothing rain falling upon cedar beams and temple courtyard flagstones.',
    icon: Icons.grain_outlined,
    emoji: '🌧️',
    glowColor: Color(0xFF818CF8),
    audioAsset: 'synthesized://gentle_rain',
  ),
  AmbientSoundscape(
    id: 'peaceful_chimes',
    name: 'Prayer Chimes',
    subtitle: 'Soothing harmonic bells',
    description: 'Soft harmonic sanctuary bells over a warm contemplative chord drone.',
    icon: Icons.notifications_none_rounded,
    emoji: '🔔',
    glowColor: Color(0xFFFBBF24),
    audioAsset: 'synthesized://peaceful_chimes',
  ),
];
