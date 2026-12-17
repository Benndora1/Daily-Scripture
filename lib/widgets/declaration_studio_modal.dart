import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../data/devotionals_data.dart';
import '../models/devotional.dart';
import '../providers/app_state_provider.dart';
import '../providers/audio_provider.dart';
import 'story_card_dialog.dart';

class DeclarationStudioModal extends ConsumerStatefulWidget {
  final Devotional devotional;
  final int initialIndex;

  const DeclarationStudioModal({
    super.key,
    required this.devotional,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<DeclarationStudioModal> createState() =>
      _DeclarationStudioModalState();
}

class _DeclarationStudioModalState extends ConsumerState<DeclarationStudioModal>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  bool _isPulsing = false;
  bool _isVoicePacing = false;
  int _spokenWordIndex = -1;
  Timer? _voicePacerTimer;
  late AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(
      0,
      widget.devotional.declarations.length - 1,
    );
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _voicePacerTimer?.cancel();
    _ambientController.dispose();
    super.dispose();
  }

  void _toggleVoiceCadencePacer() {
    HapticFeedback.lightImpact();
    if (_isVoicePacing) {
      _voicePacerTimer?.cancel();
      setState(() {
        _isVoicePacing = false;
        _spokenWordIndex = -1;
      });
      return;
    }

    final currentDec = widget.devotional.declarations[_currentIndex];
    final words = currentDec.text.split(' ');
    setState(() {
      _isVoicePacing = true;
      _spokenWordIndex = 0;
    });

    _voicePacerTimer?.cancel();
    _voicePacerTimer = Timer.periodic(const Duration(milliseconds: 340), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_spokenWordIndex < words.length - 1) {
        setState(() {
          _spokenWordIndex++;
        });
      } else {
        timer.cancel();
        setState(() {
          _isVoicePacing = false;
          _spokenWordIndex = -1;
        });
        _declareCurrentTruth();
      }
    });
  }

  void _declareCurrentTruth() {
    _voicePacerTimer?.cancel();
    HapticFeedback.mediumImpact();
    ref.read(audioProvider.notifier).playSacredChime();
    final dec = widget.devotional.declarations[_currentIndex];
    final state = ref.read(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final alreadySpoken = state.isDeclarationSpoken(
      widget.devotional.dayNumber,
      dec.id,
    );

    if (!alreadySpoken) {
      notifier.markDeclarationSpoken(widget.devotional.dayNumber, dec.id);
    } else {
      notifier.recordDecreeManifested();
    }

    setState(() {
      _isPulsing = true;
      _isVoicePacing = false;
      _spokenWordIndex = -1;
    });

    Future.delayed(const Duration(milliseconds: 480), () {
      if (!mounted) return;
      setState(() {
        _isPulsing = false;
        if (_currentIndex < widget.devotional.declarations.length - 1) {
          _currentIndex++;
        }
      });
    });
  }

  void _openPictureShareDialog(DevotionalDeclaration currentDec) {
    showDialog(
      context: context,
      builder: (_) => StoryCardDialog(
        devotional: widget.devotional,
        customText: currentDec.text,
        customReference: currentDec.reference,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final declarations = widget.devotional.declarations;
    final currentDec = declarations[_currentIndex];
    final spokenIds =
        state.spokenDeclarations[widget.devotional.dayNumber] ?? const [];
    final isCurrentSpoken = spokenIds.contains(currentDec.id);
    final isCurrentFav = notifier.isDeclarationFavorite(
      widget.devotional.dayNumber,
      currentDec.id,
    );
    final allSpoken = spokenIds.length >= declarations.length;
    final bgPhotoUrl =
        backupImages[(widget.devotional.dayNumber + _currentIndex) %
            backupImages.length];

    return Dialog.fullscreen(
      backgroundColor: const Color(0xFF080612),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle Atmospheric Background Glow
          AnimatedBuilder(
            animation: _ambientController,
            builder: (context, _) {
              final glowVal = _ambientController.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.15),
                    radius: 0.95 + (glowVal * 0.15),
                    colors: [
                      (_isPulsing || isCurrentSpoken
                              ? AppColors.emerald
                              : AppColors.gold)
                          .withAlpha(_isPulsing ? 55 : 28),
                      const Color(0xFF110D24),
                      const Color(0xFF080612),
                    ],
                  ),
                ),
              );
            },
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Segmented Story Progress Bars
                  Row(
                    children: List.generate(declarations.length, (idx) {
                      final dec = declarations[idx];
                      final isDone = spokenIds.contains(dec.id);
                      final isActive = idx == _currentIndex;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _currentIndex = idx);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            height: isActive ? 4.5 : 3.0,
                            margin: EdgeInsets.only(
                              right: idx == declarations.length - 1 ? 0 : 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: isDone
                                  ? AppColors.emerald
                                  : isActive
                                      ? AppColors.goldLight
                                      : Colors.white.withAlpha(35),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 16),

                  // 2. Top Header Bar (with Expanded to prevent any horizontal overlap)
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.gold,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    "SPEAK LIFE · CONFESSIONAL STUDIO",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.3,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Day ${widget.devotional.dayNumber} · ${widget.devotional.theme}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.instrumentSans(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: allSpoken
                              ? AppColors.emerald.withAlpha(35)
                              : AppColors.gold.withAlpha(25),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: allSpoken
                                ? AppColors.emerald
                                : AppColors.borderGold,
                          ),
                        ),
                        child: Text(
                          "${spokenIds.length}/${declarations.length} Spoken",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: allSpoken
                                ? AppColors.emerald
                                : AppColors.goldLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withAlpha(14),
                          shape: const CircleBorder(),
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 3. Scrollable Center Area so small screens never overflow vertically
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Animated Vocal Aura Orb + Live Waveform Equalizer
                            GestureDetector(
                              onTap: _toggleVoiceCadencePacer,
                              child: AnimatedScale(
                                scale: (_isPulsing || _isVoicePacing) ? 1.12 : 1.0,
                                duration: const Duration(milliseconds: 340),
                                curve: Curves.easeOutBack,
                                child: Container(
                                  width: 88,
                                  height: 88,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        (_isVoicePacing
                                                ? AppColors.goldLight
                                                : isCurrentSpoken
                                                    ? AppColors.emerald
                                                    : AppColors.gold)
                                            .withAlpha(90),
                                        Colors.transparent,
                                      ],
                                    ),
                                    border: Border.all(
                                      color: _isVoicePacing
                                          ? AppColors.goldLight
                                          : isCurrentSpoken
                                              ? AppColors.emerald
                                              : AppColors.gold,
                                      width: 1.6,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (_isVoicePacing)
                                        AnimatedBuilder(
                                          animation: _ambientController,
                                          builder: (context, _) {
                                            return Row(
                                              mainAxisSize: MainAxisSize.min,
                                              spacing: 2.5,
                                              children: List.generate(5, (barIdx) {
                                                final wave = 0.35 +
                                                    0.65 *
                                                        (0.5 +
                                                            0.5 *
                                                                math.sin(
                                                                  _ambientController
                                                                              .value *
                                                                          math.pi *
                                                                          4 +
                                                                      barIdx * 1.1,
                                                                ));
                                                return Container(
                                                  width: 3,
                                                  height: 8 + 16 * wave,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.goldLight,
                                                    borderRadius:
                                                        BorderRadius.circular(2),
                                                  ),
                                                );
                                              }),
                                            );
                                          },
                                        )
                                      else
                                        Icon(
                                          isCurrentSpoken
                                              ? Icons.verified_rounded
                                              : Icons.mic_rounded,
                                          size: 24,
                                          color: isCurrentSpoken
                                              ? AppColors.emerald
                                              : AppColors.goldLight,
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _isVoicePacing
                                            ? "SPEAKING..."
                                            : isCurrentSpoken
                                                ? "DECLARED"
                                                : "PACE VOICE",
                                        style: GoogleFonts.instrumentSans(
                                          fontSize: 8,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.1,
                                          color: _isVoicePacing
                                              ? AppColors.goldLight
                                              : isCurrentSpoken
                                                  ? AppColors.emerald
                                                  : AppColors.goldLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // 4. Main Picture-Backed Scripture Confession Card
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              child: Container(
                                key: ValueKey<int>(currentDec.id),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(26),
                                  border: Border.all(
                                    color: isCurrentSpoken
                                        ? AppColors.emerald.withAlpha(140)
                                        : AppColors.borderGold,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(150),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(25),
                                  child: Stack(
                                    children: [
                                      // Picture Background
                                      Positioned.fill(
                                        child: Image.network(
                                          bgPhotoUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            color: const Color(0xFF17122E),
                                          ),
                                        ),
                                      ),
                                      // Dark Editorial Vignette Over Picture
                                      Positioned.fill(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                const Color(
                                                  0xFF0A0816,
                                                ).withAlpha(145),
                                                const Color(
                                                  0xFF0C0A1A,
                                                ).withAlpha(215),
                                                const Color(
                                                  0xFF080612,
                                                ).withAlpha(242),
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Card Text Content
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 22,
                                          vertical: 26,
                                        ),
                                        child: Column(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withAlpha(
                                                  120,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: Colors.white24,
                                                ),
                                              ),
                                              child: Text(
                                                "SPEAK LIFE · ${_currentIndex + 1} OF ${declarations.length}",
                                                style:
                                                    GoogleFonts.instrumentSans(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 1.3,
                                                  color: AppColors.goldLight,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            if (_isVoicePacing)
                                              RichText(
                                                textAlign: TextAlign.center,
                                                text: TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: "“",
                                                      style: GoogleFonts
                                                          .dmSerifDisplay(
                                                        fontSize: 23,
                                                        height: 1.36,
                                                        color:
                                                            AppColors.goldLight,
                                                      ),
                                                    ),
                                                    ...currentDec.text
                                                        .split(' ')
                                                        .asMap()
                                                        .entries
                                                        .map((entry) {
                                                      final wIdx = entry.key;
                                                      final word = entry.value;
                                                      final isActiveWord =
                                                          wIdx ==
                                                              _spokenWordIndex;
                                                      final isPastWord =
                                                          wIdx <
                                                              _spokenWordIndex;
                                                      return TextSpan(
                                                        text: '$word ',
                                                        style: GoogleFonts
                                                            .dmSerifDisplay(
                                                          fontSize: 23,
                                                          height: 1.36,
                                                          color: isActiveWord
                                                              ? AppColors
                                                                    .goldLight
                                                              : isPastWord
                                                                  ? AppColors
                                                                        .emerald
                                                                  : Colors.white
                                                                        .withAlpha(
                                                                          165,
                                                                        ),
                                                          backgroundColor:
                                                              isActiveWord
                                                                  ? AppColors
                                                                        .gold
                                                                        .withAlpha(
                                                                          45,
                                                                        )
                                                                  : Colors
                                                                        .transparent,
                                                        ),
                                                      );
                                                    }),
                                                    TextSpan(
                                                      text: "”",
                                                      style: GoogleFonts
                                                          .dmSerifDisplay(
                                                        fontSize: 23,
                                                        height: 1.36,
                                                        color:
                                                            AppColors.goldLight,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                            else
                                              Text(
                                                "“${currentDec.text}”",
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.dmSerifDisplay(
                                                  fontSize: 23,
                                                  height: 1.36,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            const SizedBox(height: 18),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withAlpha(
                                                  130,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: AppColors.borderGold,
                                                ),
                                              ),
                                              child: Text(
                                                currentDec.reference
                                                    .toUpperCase(),
                                                style:
                                                    GoogleFonts.instrumentSans(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 1.2,
                                                  color: AppColors.goldLight,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              alignment: WrapAlignment.center,
                                              children: [
                                                _buildActionPill(
                                                  icon: isCurrentFav
                                                      ? Icons.favorite_rounded
                                                      : Icons
                                                            .favorite_border_rounded,
                                                  label: isCurrentFav
                                                      ? "Saved"
                                                      : "Save",
                                                  activeColor: isCurrentFav
                                                      ? AppColors.rose
                                                      : null,
                                                  onTap: () {
                                                    HapticFeedback.lightImpact();
                                                    notifier
                                                        .toggleFavoriteDeclaration(
                                                      widget
                                                          .devotional
                                                          .dayNumber,
                                                      currentDec.id,
                                                    );
                                                  },
                                                ),
                                                _buildActionPill(
                                                  icon: Icons.image_rounded,
                                                  label: "Share Picture Verse",
                                                  activeColor:
                                                      AppColors.goldLight,
                                                  onTap: () =>
                                                      _openPictureShareDialog(
                                                        currentDec,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 5. All Spoken Celebration Banner
                  if (allSpoken)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withAlpha(26),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.emerald.withAlpha(110),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            color: AppColors.emerald,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "All ${declarations.length} declarations spoken today! (Job 22:28)",
                              style: GoogleFonts.instrumentSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // 6. Bottom Navigation & "I Declare This Truth" CTA
                  Row(
                    children: [
                      IconButton(
                        onPressed: _currentIndex > 0
                            ? () {
                                HapticFeedback.selectionClick();
                                setState(() => _currentIndex--);
                              }
                            : null,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withAlpha(14),
                          disabledBackgroundColor: Colors.white.withAlpha(5),
                          padding: const EdgeInsets.all(14),
                        ),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: _currentIndex > 0
                              ? AppColors.textPrimary
                              : Colors.white24,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isCurrentSpoken
                                ? AppColors.emerald
                                : AppColors.gold,
                            foregroundColor: const Color(0xFF0C0A1A),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 6,
                          ),
                          onPressed: _declareCurrentTruth,
                          icon: Icon(
                            isCurrentSpoken
                                ? Icons.check_circle_rounded
                                : Icons.record_voice_over_rounded,
                            size: 19,
                          ),
                          label: Text(
                            isCurrentSpoken
                                ? (_currentIndex < declarations.length - 1
                                      ? "Declared · Next →"
                                      : "Amen · Complete")
                                : "I Declare This Truth",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: _currentIndex < declarations.length - 1
                            ? () {
                                HapticFeedback.selectionClick();
                                setState(() => _currentIndex++);
                              }
                            : null,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withAlpha(14),
                          disabledBackgroundColor: Colors.white.withAlpha(5),
                          padding: const EdgeInsets.all(14),
                        ),
                        icon: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: _currentIndex < declarations.length - 1
                              ? AppColors.textPrimary
                              : Colors.white24,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionPill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? activeColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(130),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: activeColor ?? Colors.white24,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: activeColor ?? AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.instrumentSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: activeColor ?? AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
