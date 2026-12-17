import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_colors.dart';
import '../data/soundscapes_data.dart';
import '../data/spiritual_awakening_data.dart';
import '../providers/app_state_provider.dart';
import '../providers/audio_provider.dart';
import 'sacred_orb_shader.dart';

class BreathingSanctuaryModal extends ConsumerStatefulWidget {
  final String initialMeditationId;

  const BreathingSanctuaryModal({
    super.key,
    this.initialMeditationId = 'higher-self',
  });

  @override
  ConsumerState<BreathingSanctuaryModal> createState() =>
      _BreathingSanctuaryModalState();
}

class _BreathingSanctuaryModalState
    extends ConsumerState<BreathingSanctuaryModal>
    with SingleTickerProviderStateMixin {
  late String _selectedId;
  int _stepIndex = 0;
  bool _isPlaying = true;
  bool _isCompleted = false;
  String _breathPhase = 'inhale'; // 'inhale' | 'hold' | 'exhale' | 'still'
  int _breathCount = 4;
  int _secondsElapsed = 0;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialMeditationId;
    _startBreathingLoop();
  }

  void _startBreathingLoop() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isPlaying || _isCompleted) return;
      setState(() {
        _secondsElapsed++;
        if (_breathCount <= 1) {
          if (_breathPhase == 'inhale') {
            _breathPhase = 'hold';
            _breathCount = 4;
          } else if (_breathPhase == 'hold') {
            _breathPhase = 'exhale';
            _breathCount = 4;
          } else if (_breathPhase == 'exhale') {
            _breathPhase = 'still';
            _breathCount = 2;
          } else {
            _breathPhase = 'inhale';
            _breathCount = 4;
          }
        } else {
          _breathCount--;
        }
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    final minutes = (_secondsElapsed / 60).ceil();
    if (minutes > 0 && !_isCompleted) {
      ref.read(appStateProvider.notifier).recordMeditation(minutes);
    }
    super.dispose();
  }

  Color _phaseColor() {
    switch (_breathPhase) {
      case 'inhale':
        return AppColors.breatheInhale; // Warm Radiant Gold
      case 'hold':
        return AppColors.breatheHold; // Sacred Emerald Grace
      case 'exhale':
        return AppColors.breatheExhale; // Tranquil Celestial Teal
      case 'still':
      default:
        return AppColors.breatheStill; // Contemplative Amethyst
    }
  }

  String _phaseTitle() {
    switch (_breathPhase) {
      case 'inhale':
        return 'INHALE PEACE';
      case 'hold':
        return 'HOLD IN GRACE';
      case 'exhale':
        return 'EXHALE STRIVING';
      case 'still':
      default:
        return 'BE STILL';
    }
  }

  String _phaseCaption() {
    switch (_breathPhase) {
      case 'inhale':
        return 'Breathe in Ruach (Holy Spirit)...';
      case 'hold':
        return 'Rest in His Sacred Presence...';
      case 'exhale':
        return 'Release striving & surrender...';
      case 'still':
      default:
        return 'Stillness in Christ...';
    }
  }

  double _phaseScale() {
    switch (_breathPhase) {
      case 'inhale':
        return 1.15;
      case 'hold':
        return 1.15;
      case 'exhale':
        return 0.86;
      case 'still':
      default:
        return 0.96;
    }
  }

  void _finishMeditation(ContemplativeMeditation med) {
    setState(() {
      _isCompleted = true;
      _isPlaying = false;
    });
    ref.read(appStateProvider.notifier).recordMeditation(med.minutes);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🕊️ ${med.minutes} min sealed in God\'s presence!'),
        backgroundColor: AppColors.bgCard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioProvider);
    final audioNotifier = ref.read(audioProvider.notifier);
    final appState = ref.watch(appStateProvider);
    final isMorning = appState.dailyRhythm == 'morning';
    final rhythmVerse =
        isMorning ? morningMeditationVerses.first : eveningMeditationVerses.first;

    final selectedMed = contemplativeMeditations.firstWhere(
      (m) => m.id == _selectedId,
      orElse: () => contemplativeMeditations.first,
    );
    final currentStep =
        selectedMed.steps[_stepIndex.clamp(0, selectedMed.steps.length - 1)];
    final phaseColor = _phaseColor();

    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.borderGold, width: 1),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Modal Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
              child: Row(
                children: [
                  Text(selectedMed.icon, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'CHRISTIAN CONTEMPLATION',
                              style: GoogleFonts.instrumentSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: AppColors.gold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                selectedMed.duration,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedMed.title,
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 17,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 20,
                      color: AppColors.textTertiary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Session Selector Strip
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.white10),
                  bottom: BorderSide(color: Colors.white10),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: contemplativeMeditations.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final med = contemplativeMeditations[idx];
                  final isSelected = med.id == _selectedId;
                  return Center(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedId = med.id;
                          _stepIndex = 0;
                          _isCompleted = false;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.gold
                              : Colors.white.withAlpha(14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(med.icon, style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 5),
                            Text(
                              med.badge,
                              style: GoogleFonts.instrumentSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.black
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Scrollable Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: !_isCompleted
                    ? Column(
                        children: [
                          // Impeller GPU Shader Breathing Orb (Inhale = Gold, Hold = Emerald, Exhale = Teal, Still = Amethyst)
                          const SizedBox(height: 8),
                          SacredOrbShaderWidget(
                            phaseColor: phaseColor,
                            scale: _isPlaying ? _phaseScale() : 1.0,
                            isActive: _isPlaying,
                            size: 168,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$_breathCount',
                                  style: GoogleFonts.dmSerifDisplay(
                                    fontSize: 34,
                                    color: phaseColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: phaseColor.withAlpha(35),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _phaseTitle(),
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _phaseCaption(),
                            style: GoogleFonts.lora(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: phaseColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Phase Legend Pills
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildPhaseDot('Inhale', AppColors.breatheInhale,
                                  _breathPhase == 'inhale'),
                              const SizedBox(width: 10),
                              _buildPhaseDot('Hold', AppColors.breatheHold,
                                  _breathPhase == 'hold'),
                              const SizedBox(width: 10),
                              _buildPhaseDot('Exhale', AppColors.breatheExhale,
                                  _breathPhase == 'exhale'),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                setState(() => _isPlaying = !_isPlaying),
                            icon: Icon(
                              _isPlaying
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                              size: 16,
                              color: AppColors.textTertiary,
                            ),
                            label: Text(
                              _isPlaying ? 'Pause Pacer' : 'Resume Pacer',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),

                          // Contemplation Step Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(10),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'STEP ${_stepIndex + 1} OF ${selectedMed.steps.length} • ${currentStep.phase.toUpperCase()}',
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                    color: AppColors.gold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  currentStep.title,
                                  style: GoogleFonts.dmSerifDisplay(
                                    fontSize: 18,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  currentStep.guidance,
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Divine Word Anchor + Morning/Evening Meditation Verse
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.gold.withAlpha(25),
                                  AppColors.royalPurple.withAlpha(18),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.borderGold),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '✦ DIVINE WORD ANCHOR',
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.gold,
                                      ),
                                    ),
                                    Text(
                                      selectedMed.scriptureReference,
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.goldLight,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '“${selectedMed.scriptureVerse}”',
                                  style: GoogleFonts.lora(
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                    height: 1.45,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const Divider(color: Colors.white12, height: 18),
                                Text(
                                  '${rhythmVerse.emoji} ${rhythmVerse.badge} (${rhythmVerse.reference}): “${rhythmVerse.verse}”',
                                  style: GoogleFonts.lora(
                                    fontSize: 11.5,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Ambient Soundscape Selector Bar
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(8),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Row(
                              children: [
                                const Text(
                                  '🎵 Ambient:',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: soundscapesList.map((s) {
                                        final active =
                                            audio.currentSoundscape?.id ==
                                                    s.id &&
                                                audio.isPlaying;
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(right: 6),
                                          child: GestureDetector(
                                            onTap: () => audioNotifier
                                                .toggleSoundscape(s),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: active
                                                    ? AppColors.gold
                                                    : Colors.white10,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                '${s.emoji} ${s.name.split(' ').last}',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: active
                                                      ? Colors.black
                                                      : AppColors.textSecondary,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            const Text('🕊️', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 10),
                            Text(
                              'Sacred Communion Complete',
                              style: GoogleFonts.dmSerifDisplay(
                                fontSize: 22,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'You have anchored ${selectedMed.minutes} minutes in heavenly stillness.',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withAlpha(22),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderGold),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'HIGHER SELF AFFIRMATION',
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '“${selectedMed.affirmation}”',
                                    style: GoogleFonts.lora(
                                      fontSize: 15,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.textPrimary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),

            // Footer Navigation
            Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white10)),
              ),
              child: !_isCompleted
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _stepIndex > 0
                              ? () => setState(() => _stepIndex--)
                              : null,
                          child: const Text('← Previous'),
                        ),
                        Row(
                          children: List.generate(
                            selectedMed.steps.length,
                            (idx) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              width: idx == _stepIndex ? 16 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: idx == _stepIndex
                                    ? AppColors.gold
                                    : Colors.white24,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            if (_stepIndex < selectedMed.steps.length - 1) {
                              setState(() => _stepIndex++);
                            } else {
                              _finishMeditation(selectedMed);
                            }
                          },
                          child: Text(
                            _stepIndex == selectedMed.steps.length - 1
                                ? 'Seal ✨'
                                : 'Next Step →',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Amen · Return to Sanctuary',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhaseDot(String label, Color color, bool active) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? color : color.withAlpha(80),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            color: active ? color : AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}
