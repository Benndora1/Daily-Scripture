import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../data/soundscapes_data.dart';
import '../data/spiritual_awakening_data.dart';
import '../providers/app_state_provider.dart';
import '../providers/audio_provider.dart';
import '../widgets/breathing_sanctuary_modal.dart';
import '../widgets/faith_manifestation_modal.dart';
import '../widgets/gratitude_altar_dialog.dart';
import '../widgets/sacred_orb_shader.dart';

class SanctuaryScreen extends ConsumerStatefulWidget {
  const SanctuaryScreen({super.key});

  @override
  ConsumerState<SanctuaryScreen> createState() => _SanctuaryScreenState();
}

class _SanctuaryScreenState extends ConsumerState<SanctuaryScreen> {
  bool _breathingActive = false;
  String _breathPhase = 'idle'; // idle | inhale | hold | exhale
  int _breathCount = 4;
  Timer? _breathTimer;
  String? _expandedStoryId;

  @override
  void dispose() {
    _breathTimer?.cancel();
    super.dispose();
  }

  void _toggleInlineBreathing() {
    if (_breathingActive) {
      _breathTimer?.cancel();
      setState(() {
        _breathingActive = false;
        _breathPhase = 'idle';
        _breathCount = 4;
      });
    } else {
      setState(() {
        _breathingActive = true;
        _breathPhase = 'inhale';
        _breathCount = 4;
      });
      _startInlineBreathingLoop();
    }
  }

  void _startInlineBreathingLoop() {
    _breathTimer?.cancel();
    String currentPhase = 'inhale';
    int counter = 4;

    _breathTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_breathingActive) {
        timer.cancel();
        return;
      }
      counter--;
      if (counter <= 0) {
        if (currentPhase == 'inhale') {
          currentPhase = 'hold';
          counter = 4;
        } else if (currentPhase == 'hold') {
          currentPhase = 'exhale';
          counter = 6;
        } else {
          currentPhase = 'inhale';
          counter = 4;
        }
      }
      setState(() {
        _breathPhase = currentPhase;
        _breathCount = counter;
      });
    });
  }

  Color _getPhaseColor() {
    switch (_breathPhase) {
      case 'inhale':
        return AppColors.breatheInhale; // Warm Gold (#C8A45A)
      case 'hold':
        return AppColors.breatheHold; // Emerald Green (#34D399)
      case 'exhale':
        return AppColors.breatheExhale; // Celestial Teal (#38BDF8)
      default:
        return AppColors.gold;
    }
  }

  String _getPhaseLabel() {
    switch (_breathPhase) {
      case 'inhale':
        return "Inhale God's Peace";
      case 'hold':
        return "Hold & Rest in Him";
      case 'exhale':
        return "Exhale Every Burden";
      default:
        return "Tap to Begin Breathing";
    }
  }

  double _getOrbScale() {
    switch (_breathPhase) {
      case 'inhale':
        return 1.22;
      case 'hold':
        return 1.28;
      case 'exhale':
        return 0.86;
      default:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final audio = ref.watch(audioProvider);
    final audioNotifier = ref.read(audioProvider.notifier);
    final phaseColor = _getPhaseColor();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header
              Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 15, color: AppColors.gold),
                  const SizedBox(width: 6),
                  Text(
                    "STILLNESS & PEACE",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.4, color: AppColors.gold),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "Peace Sanctuary",
                style: Theme.of(context).textTheme.displayLarge?.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                "“Be still, and know that I am God.” — Psalm 46:10",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontStyle: FontStyle.italic, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),

              // 2. Guided Breathing Pacer Card (Distinct Colors for Inhale, Hold, Exhale)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      phaseColor.withAlpha(32),
                      AppColors.bgCard,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: phaseColor.withAlpha(110),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.air_rounded, size: 15, color: phaseColor),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                "GUIDED BREATHING PACER (4-4-6)",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2, color: phaseColor),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => const BreathingSanctuaryModal(),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Text(
                              "Full Sanctuary →",
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.goldLight),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Animated Impeller GPU Shader Breathing Orb
                    Semantics(
                      button: true,
                      label: _breathingActive
                          ? '${_getPhaseLabel()}, $_breathCount seconds remaining. Tap to stop breathing exercise.'
                          : 'Start 4-4-6 guided breathing exercise',
                      child: GestureDetector(
                        onTap: _toggleInlineBreathing,
                        child: SacredOrbShaderWidget(
                          phaseColor: phaseColor,
                          scale: _getOrbScale(),
                          isActive: _breathingActive,
                          size: 170,
                          semanticLabel: _breathingActive
                              ? '${_getPhaseLabel()}, $_breathCount seconds'
                              : 'Breathing sanctuary orb',
                          child: _breathingActive
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "$_breathCount",
                                    style: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.white),
                                  ),
                                  Text(
                                    _breathPhase.toUpperCase(),
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.4, color: Colors.white),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.air_rounded,
                                    size: 28,
                                    color: phaseColor,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "START",
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.4, color: phaseColor),
                                  ),
                                ],
                              ),
                      ),
                      ),
                    ),

                    const SizedBox(height: 14),
                    Text(
                      _getPhaseLabel(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: _breathingActive ? phaseColor : AppColors.textPrimary),
                    ),
                    const SizedBox(height: 12),

                    // Phase Color Legend Strip (Inhale = Gold, Hold = Emerald, Exhale = Teal)
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildPhaseBadge(
                          "Inhale (4s)",
                          AppColors.breatheInhale,
                          _breathPhase == 'inhale',
                        ),
                        _buildPhaseBadge(
                          "Hold (4s)",
                          AppColors.breatheHold,
                          _breathPhase == 'hold',
                        ),
                        _buildPhaseBadge(
                          "Exhale (6s)",
                          AppColors.breatheExhale,
                          _breathPhase == 'exhale',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _breathingActive
                            ? Colors.white.withAlpha(20)
                            : AppColors.gold,
                        foregroundColor:
                            _breathingActive ? AppColors.textPrimary : const Color(0xFF0C0A1A),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _toggleInlineBreathing,
                      child: Text(
                        _breathingActive ? "Stop Breathing Exercise" : "Start Breathing Exercise",
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // 3. Peaceful Soundscapes Section
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    "Peaceful Soundscapes",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                  ),
                  if (audio.isPlaying && audio.currentSoundscape != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withAlpha(35),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.emerald.withAlpha(100)),
                      ),
                      child: Text(
                        "Playing • ${audio.currentSoundscape!.name}",
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.emerald),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "Tap any soundscape to stream synthesized peaceful worship frequencies",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),

              // 2x2 Grid of Soundscapes
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: soundscapesList.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.92,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final item = soundscapesList[index];
                  final isCurrent = audio.currentSoundscape?.id == item.id;
                  final isPlaying = isCurrent && audio.isPlaying;

                  return GestureDetector(
                    onTap: () => audioNotifier.toggleSoundscape(item),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isPlaying ? item.glowColor.withAlpha(32) : AppColors.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isPlaying ? item.glowColor : AppColors.borderSubtle,
                          width: isPlaying ? 1.5 : 0.8,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(item.emoji, style: const TextStyle(fontSize: 24)),
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isPlaying
                                      ? item.glowColor
                                      : Colors.white.withAlpha(15),
                                ),
                                child: Icon(
                                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  size: 17,
                                  color: isPlaying ? const Color(0xFF0C0A1A) : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: isPlaying ? item.glowColor : AppColors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textTertiary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Inline Volume Slider & Sleep Timer Box (Visible when a soundscape is active)
              if (audio.currentSoundscape != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderGold),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Volume Slider Row (No volume icon clutter, clean text + percentage)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Audio Level • ${audio.currentSoundscape!.name}",
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            "${(audio.volume * 100).round()}%",
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.goldLight),
                          ),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.gold,
                          inactiveTrackColor: Colors.white12,
                          thumbColor: AppColors.goldLight,
                          overlayColor: AppColors.gold.withAlpha(30),
                          trackHeight: 4,
                        ),
                        child: Slider(
                          value: audio.volume,
                          min: 0.0,
                          max: 1.0,
                          onChanged: (val) => audioNotifier.setVolume(val),
                        ),
                      ),
                      const Divider(color: Colors.white12, height: 16),

                      // Sleep Timer Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            audio.sleepTimerMinutes != null
                                ? "Sleep Timer (${audio.sleepTimerMinutes}m left)"
                                : "Sleep Timer",
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          Row(
                            children: [
                              for (final mins in [15, 30, 60])
                                Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: GestureDetector(
                                    onTap: () => audioNotifier.setSleepTimer(mins),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: audio.sleepTimerMinutes == mins
                                            ? AppColors.gold
                                            : Colors.white.withAlpha(12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        "${mins}m",
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: audio.sleepTimerMinutes == mins
                                              ? const Color(0xFF0C0A1A)
                                              : AppColors.textSecondary),
                                      ),
                                    ),
                                  ),
                                ),
                              if (audio.sleepTimerMinutes != null)
                                Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: GestureDetector(
                                    onTap: () => audioNotifier.cancelSleepTimer(),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AppColors.rose.withAlpha(35),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        "Off",
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.rose),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 26),

              // 4. Contemplative Christian Meditations (4 Guided Sessions)
              Text(
                "Contemplative Meditations",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                "5-step Scripture-anchored stillness & Ruach breath sessions",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              ...contemplativeMeditations.map((med) {
                return GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) =>
                          BreathingSanctuaryModal(initialMeditationId: med.id),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.gold.withAlpha(25),
                            border: Border.all(color: AppColors.borderGold),
                          ),
                          child: const Icon(Icons.self_improvement_rounded,
                              color: AppColors.goldLight, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    med.subtitle.toUpperCase(),
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.0, color: AppColors.gold),
                                  ),
                                  Text(
                                    "• ${med.duration}",
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textTertiary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                med.title,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "“${med.scriptureVerse}” — ${med.scriptureReference}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontStyle: FontStyle.italic, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.play_circle_fill_rounded,
                            color: AppColors.gold, size: 28),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 24),

              // 5. Night Scripture Meditations (Bedtime Stories)
              Row(
                children: [
                  const Icon(Icons.nights_stay_rounded,
                      size: 16, color: Color(0xFFA5B4FC)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "Night Scripture Meditations",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "Soothing bedtime scripture reflections with gentle background music",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              ...bedtimeScriptureStories.map((story) {
                final isStoryPlaying =
                    audio.activeNarrationTitle == story.title && audio.isNarrating;
                final isExpanded = _expandedStoryId == story.title;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isStoryPlaying
                        ? const Color(0xFF4F46E5).withAlpha(35)
                        : AppColors.bgCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isStoryPlaying
                          ? const Color(0xFF818CF8)
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              audioNotifier.toggleBedtimeStory(story.title);
                              setState(() {
                                _expandedStoryId = story.title;
                              });
                            },
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isStoryPlaying
                                    ? const Color(0xFF818CF8)
                                    : const Color(0xFF6366F1).withAlpha(35),
                              ),
                              child: Icon(
                                isStoryPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: isStoryPlaying
                                    ? const Color(0xFF0C0A1A)
                                    : const Color(0xFFA5B4FC),
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _expandedStoryId =
                                      isExpanded ? null : story.title;
                                });
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    story.title,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "${story.subtitle} • ${story.time}",
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: const Color(0xFFA5B4FC)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: isExpanded
                                ? 'Collapse reflection'
                                : 'Expand reflection',
                            icon: Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textTertiary,
                            ),
                            onPressed: () {
                              setState(() {
                                _expandedStoryId = isExpanded ? null : story.title;
                              });
                            },
                          ),
                        ],
                      ),
                      if (isExpanded) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(70),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Text(
                            story.script,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),

              const SizedBox(height: 20),

              // 6. Quick Gateways: Faith Decrees & Gratitude Altar
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => const FaithManifestationModal(),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderGold),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.record_voice_over_rounded,
                                color: AppColors.goldLight, size: 22),
                            const SizedBox(height: 8),
                            Text(
                              "Faith Decrees",
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                            ),
                            Text(
                              "${state.manifestedDecrees} Decrees Established",
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => const GratitudeAltarDialog(),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.emerald.withAlpha(80)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.local_fire_department_rounded,
                                color: AppColors.emerald, size: 22),
                            const SizedBox(height: 8),
                            Text(
                              "Gratitude Altar",
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                            ),
                            Text(
                              "${state.gratitudeEntries.length} Stones Raised",
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseBadge(String text, Color color, bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isActive ? color.withAlpha(45) : Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? color : color.withAlpha(70),
          width: isActive ? 1.4 : 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: isActive ? FontWeight.w800 : FontWeight.w600, color: isActive ? color : AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
