import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_colors.dart';
import '../providers/audio_provider.dart';

class AudioPlayerBar extends ConsumerWidget {
  final VoidCallback? onOpenSanctuary;

  const AudioPlayerBar({super.key, this.onOpenSanctuary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(audioProvider);
    final notifier = ref.read(audioProvider.notifier);
    final soundscape = audio.currentSoundscape;

    if ((soundscape == null || !audio.isPlaying) && !audio.isNarrating) {
      return const SizedBox.shrink();
    }

    final titleText = audio.isNarrating && audio.activeNarrationTitle != null
        ? audio.activeNarrationTitle!
        : (soundscape?.name ?? 'Sanctuary Audio');

    final subtitleText = audio.sleepSecondsLeft != null
        ? "${soundscape?.name ?? 'Ambient'} · ${audio.sleepSecondsLeft! ~/ 60}:${(audio.sleepSecondsLeft! % 60).toString().padLeft(2, '0')} left"
        : audio.isNarrating
            ? "${audio.narrationSection} · ${soundscape?.name ?? 'Worship Pad'}"
            : audio.isSynthesizing
                ? "Isolate Synthesizing 16-bit PCM..."
                : "Synthesized Sanctuary Frequency Active";

    return GestureDetector(
      onTap: onOpenSanctuary,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xF51B1534), Color(0xFA0C0A1A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.gold.withAlpha(110), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(160),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                spacing: 10,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gold.withAlpha(32),
                      border: Border.all(color: AppColors.borderGold),
                    ),
                    child: const Icon(
                      Icons.graphic_eq_rounded,
                      size: 17,
                      color: AppColors.goldLight,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          titleText,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          spacing: 6,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.emerald,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                subtitleText,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.goldLight),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (audio.isNarrating)
                    Semantics(
                      button: true,
                      label:
                          'Change narration speed, currently ${audio.narrationSpeed}x',
                      child: Tooltip(
                        message: 'Change narration speed',
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            notifier.cycleNarrationSpeed();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withAlpha(28),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderGold),
                            ),
                            child: Text(
                              "${audio.narrationSpeed}x",
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.goldLight),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Semantics(
                    button: true,
                    label: 'Stop sanctuary audio and narration',
                    child: Tooltip(
                      message: 'Stop audio',
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          notifier.stopSoundscape();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.stop_rounded,
                            size: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (audio.isNarrating)
              LinearProgressIndicator(
                value: audio.narrationProgress,
                minHeight: 2.5,
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.goldLight,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
