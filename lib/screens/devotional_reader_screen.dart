import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/bible_translations.dart';
import '../core/theme/app_colors.dart';
import '../data/devotionals_data.dart';
import '../data/soundscapes_data.dart';
import '../models/devotional.dart';
import '../providers/app_state_provider.dart';
import '../providers/audio_provider.dart';
import '../widgets/declaration_studio_modal.dart';
import '../widgets/paywall_dialog.dart';
import '../widgets/story_card_dialog.dart';

class DevotionalReaderScreen extends ConsumerStatefulWidget {
  final Devotional devotional;

  const DevotionalReaderScreen({
    super.key,
    required this.devotional,
  });

  @override
  ConsumerState<DevotionalReaderScreen> createState() =>
      _DevotionalReaderScreenState();
}

class _DevotionalReaderScreenState
    extends ConsumerState<DevotionalReaderScreen> {
  late TextEditingController _noteController;
  final ScrollController _scrollController = ScrollController();

  double _scrollProgress = 0.0;
  double _fontScale = 1.0; // 0.92, 1.0, 1.12, 1.24
  String _studyMode = 'devotional'; // 'devotional' | 'lectio'
  bool _noteSavedToast = false;

  // Lectio Divina 60s Contemplatio Timer
  int _contemplatioSeconds = 60;
  bool _contemplatioRunning = false;
  Timer? _contemplatioTimer;

  @override
  void initState() {
    super.initState();
    final existingNote =
        ref.read(appStateProvider).devotionalNotes[widget.devotional.dayNumber] ??
            '';
    _noteController = TextEditingController(text: existingNote);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return;
    final progress = (_scrollController.offset / maxScroll).clamp(0.0, 1.0);
    if ((progress - _scrollProgress).abs() > 0.01) {
      setState(() {
        _scrollProgress = progress;
      });
    }
  }

  void _cycleFontScale() {
    HapticFeedback.selectionClick();
    setState(() {
      if (_fontScale == 1.0) {
        _fontScale = 1.12;
      } else if (_fontScale == 1.12) {
        _fontScale = 1.24;
      } else if (_fontScale == 1.24) {
        _fontScale = 0.92;
      } else {
        _fontScale = 1.0;
      }
    });
  }

  void _toggleContemplatioTimer() {
    HapticFeedback.lightImpact();
    if (_contemplatioRunning) {
      _contemplatioTimer?.cancel();
      setState(() => _contemplatioRunning = false);
      return;
    }

    setState(() {
      if (_contemplatioSeconds <= 0) {
        _contemplatioSeconds = 60;
      }
      _contemplatioRunning = true;
    });

    _contemplatioTimer?.cancel();
    _contemplatioTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_contemplatioSeconds <= 1) {
        timer.cancel();
        HapticFeedback.mediumImpact();
        ref.read(appStateProvider.notifier).recordMeditation(1);
        setState(() {
          _contemplatioSeconds = 0;
          _contemplatioRunning = false;
        });
      } else {
        setState(() {
          _contemplatioSeconds--;
        });
      }
    });
  }

  void _resetContemplatioTimer() {
    HapticFeedback.selectionClick();
    _contemplatioTimer?.cancel();
    setState(() {
      _contemplatioRunning = false;
      _contemplatioSeconds = 60;
    });
  }

  @override
  void dispose() {
    _contemplatioTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final audio = ref.watch(audioProvider);
    final audioNotifier = ref.read(audioProvider.notifier);
    final dev = widget.devotional;

    final isCompleted = state.completedDevotionals.contains(dev.dayNumber);
    final isBookmarked = state.bookmarkedDevotionals.contains(dev.dayNumber);
    final isThisAudioPlaying =
        audio.activeNarrationDay == dev.dayNumber && audio.isNarrating;
    final isAmbientPlaying = audio.isPlaying && audio.currentSoundscape != null;

    final localizedVerseText = getLocalizedVerseText(
      dev.keyVerse.reference,
      dev.keyVerse.text,
      state.preferredTranslation,
    );

    final spokenCount = (state.spokenDeclarations[dev.dayNumber] ?? []).length;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // 1. Clean Hero SliverAppBar (Zero Icon Crowding or Title Overlap)
              SliverAppBar(
                expandedHeight: 330,
                pinned: true,
                backgroundColor: const Color(0xFF0C0A1A),
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withAlpha(150),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  // Font Size Adjuster Pill
                  Center(
                    child: GestureDetector(
                      onTap: _cycleFontScale,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(150),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: _fontScale != 1.0
                                ? AppColors.gold
                                : Colors.white24,
                          ),
                        ),
                        child: Text(
                          _fontScale == 1.0
                              ? "Aa"
                              : "Aa ${(_fontScale * 100).round()}%",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _fontScale != 1.0
                                ? AppColors.goldLight
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Share Picture Verse Button
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => StoryCardDialog(devotional: dev),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(150),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderGold),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.image_rounded,
                              size: 14,
                              color: AppColors.goldLight,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "Share Picture",
                              style: GoogleFonts.instrumentSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Bookmark Toggle
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.black.withAlpha(150),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        tooltip: "Bookmark",
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 18,
                          color: isBookmarked
                              ? AppColors.goldLight
                              : Colors.white,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          notifier.toggleDevotionalBookmark(dev.dayNumber);
                        },
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'devotional-hero-${dev.dayNumber}',
                        child: Image.network(
                          dev.coverImage,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(dev.gradientStart),
                                  Color(dev.gradientEnd),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withAlpha(90),
                              const Color(0xFF0C0A1A).withAlpha(165),
                              const Color(0xFF0C0A1A),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.62, 1.0],
                          ),
                        ),
                      ),
                      // Safe padded hero text container so it never collides with top app bar
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 64, 20, 16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.gold.withAlpha(45),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.borderGold,
                                      ),
                                    ),
                                    child: Text(
                                      "SPEAK LIFE · DAY ${dev.dayNumber}",
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.2,
                                        color: AppColors.goldLight,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withAlpha(130),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.white12),
                                    ),
                                    child: Text(
                                      "${dev.theme} · ${dev.readTime}",
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                dev.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.dmSerifDisplay(
                                  fontSize: 27,
                                  height: 1.15,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                dev.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Main Reader Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author + Audio Narration + Ambient Pad Bar
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.gold.withAlpha(30),
                                border: Border.all(color: AppColors.borderGold),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                dev.author.name
                                    .split(' ')
                                    .map((e) => e[0])
                                    .take(2)
                                    .join(),
                                style: GoogleFonts.dmSerifDisplay(
                                  fontSize: 13,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dev.author.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    dev.author.role,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 10.5,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Ambient Worship Pad Toggle
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                if (isAmbientPlaying) {
                                  audioNotifier.stopSoundscape();
                                } else {
                                  audioNotifier.toggleSoundscape(
                                    soundscapesList.first,
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isAmbientPlaying
                                      ? AppColors.emerald.withAlpha(32)
                                      : Colors.white.withAlpha(12),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isAmbientPlaying
                                        ? AppColors.emerald
                                        : Colors.white12,
                                  ),
                                ),
                                child: Icon(
                                  Icons.spatial_audio_off_rounded,
                                  size: 15,
                                  color: isAmbientPlaying
                                      ? AppColors.emerald
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Audio Narration Toggle
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                audioNotifier.toggleDevotionalNarration(
                                  dayNumber: dev.dayNumber,
                                  title: dev.title,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isThisAudioPlaying
                                      ? AppColors.gold
                                      : AppColors.gold.withAlpha(28),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.borderGold,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isThisAudioPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      size: 15,
                                      color: isThisAudioPlaying
                                          ? const Color(0xFF0C0A1A)
                                          : AppColors.goldLight,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      isThisAudioPlaying ? "Pause" : "Listen",
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isThisAudioPlaying
                                            ? const Color(0xFF0C0A1A)
                                            : AppColors.goldLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Live Voice Narration Teleprompter & Word-by-Word Highlight Panel
                      if (isThisAudioPlaying) ...[
                        _buildLiveNarrationTeleprompter(
                          dev: dev,
                          localizedVerseText: localizedVerseText,
                          audio: audio,
                          audioNotifier: audioNotifier,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 3. Picture-Backed Key Scripture Card with Bible Translation Switcher
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.borderGold,
                            width: 1.1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(21),
                          child: Stack(
                            children: [
                              // Picture Background
                              Positioned.fill(
                                child: Image.network(
                                  dev.coverImage,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    color: const Color(0xFF18122E),
                                  ),
                                ),
                              ),
                              // Dark Vignette Overlay
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF0C0A1A).withAlpha(165),
                                        const Color(0xFF0C0A1A).withAlpha(232),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "KEY SCRIPTURE",
                                          style: GoogleFonts.instrumentSans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.3,
                                            color: AppColors.gold,
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: BibleTranslation.values.map(
                                            (t) {
                                              final isSelected =
                                                  state.preferredTranslation ==
                                                  t;
                                              return GestureDetector(
                                                onTap: () {
                                                  HapticFeedback
                                                      .selectionClick();
                                                  notifier.setTranslation(t);
                                                },
                                                child: Container(
                                                  margin:
                                                      const EdgeInsets.only(
                                                    left: 4,
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2.5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? AppColors.gold
                                                        : Colors.black
                                                              .withAlpha(120),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      6,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    t.key,
                                                    style: GoogleFonts
                                                        .instrumentSans(
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: isSelected
                                                          ? const Color(
                                                              0xFF0C0A1A,
                                                            )
                                                          : AppColors
                                                                .textSecondary,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ).toList(),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      "“$localizedVerseText”",
                                      style: GoogleFonts.lora(
                                        fontSize: 16 * _fontScale,
                                        fontStyle: FontStyle.italic,
                                        height: 1.55,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "— ${dev.keyVerse.reference} (${state.preferredTranslation.key})",
                                            style: GoogleFonts.instrumentSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.goldLight,
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            showDialog(
                                              context: context,
                                              builder: (_) => StoryCardDialog(
                                                devotional: dev,
                                                customText: localizedVerseText,
                                                customReference:
                                                    "${dev.keyVerse.reference} (${state.preferredTranslation.key})",
                                              ),
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withAlpha(
                                                140,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: AppColors.borderGold,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.image_rounded,
                                                  size: 13,
                                                  color: AppColors.goldLight,
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  "Share Picture Verse",
                                                  style: GoogleFonts
                                                      .instrumentSans(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.goldLight,
                                                  ),
                                                ),
                                              ],
                                            ),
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

                      const SizedBox(height: 18),

                      // Segmented Study Mode Switcher: Daily Reading (Free) vs Lectio Divina (Pro)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _studyMode = 'devotional');
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _studyMode == 'devotional'
                                        ? AppColors.gold
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "Daily Devotional (Free)",
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: _studyMode == 'devotional'
                                          ? const Color(0xFF0C0A1A)
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  if (!state.isPremium) {
                                    showDialog(
                                      context: context,
                                      builder: (_) => const PaywallDialog(),
                                    );
                                  } else {
                                    setState(() => _studyMode = 'lectio');
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _studyMode == 'lectio'
                                        ? AppColors.gold
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (!state.isPremium)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 4),
                                          child: Icon(
                                            Icons.lock_rounded,
                                            size: 12,
                                            color: AppColors.goldLight,
                                          ),
                                        ),
                                      Flexible(
                                        child: Text(
                                          "Lectio Divina (Pro)",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.instrumentSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: _studyMode == 'lectio'
                                                ? const Color(0xFF0C0A1A)
                                                : AppColors.goldLight,
                                          ),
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

                      const SizedBox(height: 20),

                      if (_studyMode == 'lectio')
                        _buildLectioDivinaView(dev)
                      else
                        _buildExpositionAndWordStudyView(
                          dev,
                          state,
                          notifier,
                          spokenCount,
                          isCompleted,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Top Golden Scroll Progress Indicator
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: LinearProgressIndicator(
                  value: _scrollProgress,
                  minHeight: 2.5,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.gold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveNarrationTeleprompter({
    required Devotional dev,
    required String localizedVerseText,
    required AudioState audio,
    required AudioNotifier audioNotifier,
  }) {
    final String activeExcerpt;
    final double sectionLocalProgress;
    if (audio.narrationProgress < 0.18) {
      activeExcerpt = localizedVerseText;
      sectionLocalProgress = (audio.narrationProgress / 0.18).clamp(0.0, 1.0);
    } else if (audio.narrationProgress < 0.60) {
      activeExcerpt = dev.reflection.intro;
      sectionLocalProgress =
          ((audio.narrationProgress - 0.18) / 0.42).clamp(0.0, 1.0);
    } else if (audio.narrationProgress < 0.78) {
      activeExcerpt = dev.prayer.text;
      sectionLocalProgress =
          ((audio.narrationProgress - 0.60) / 0.18).clamp(0.0, 1.0);
    } else {
      activeExcerpt = dev.declarations.first.text;
      sectionLocalProgress =
          ((audio.narrationProgress - 0.78) / 0.22).clamp(0.0, 1.0);
    }

    final words = activeExcerpt.split(' ');
    final activeWordIdx =
        (sectionLocalProgress * words.length).floor().clamp(0, words.length - 1);

    final elapsedMin = audio.narrationElapsedSeconds ~/ 60;
    final elapsedSec =
        (audio.narrationElapsedSeconds % 60).toString().padLeft(2, '0');
    final totalMin = audio.narrationTotalSeconds ~/ 60;
    final totalSec =
        (audio.narrationTotalSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gold.withAlpha(32),
            const Color(0xFF141028),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withAlpha(130)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                spacing: 6,
                children: [
                  const Icon(
                    Icons.graphic_eq_rounded,
                    size: 15,
                    color: AppColors.goldLight,
                  ),
                  Text(
                    "LIVE VOICE CADENCE · ${audio.narrationSection.toUpperCase()}",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: AppColors.goldLight,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  audioNotifier.cycleNarrationSpeed();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(120),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderGold),
                  ),
                  child: Text(
                    "Speed ${audio.narrationSpeed}x",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.goldLight,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Word-by-word highlighted teleprompter
          RichText(
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              children: List.generate(words.length, (i) {
                final isCurrent = i == activeWordIdx;
                final isPast = i < activeWordIdx;
                return TextSpan(
                  text: '${words[i]} ',
                  style: GoogleFonts.lora(
                    fontSize: 13.5,
                    fontStyle: FontStyle.italic,
                    height: 1.45,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                    color: isCurrent
                        ? AppColors.goldLight
                        : isPast
                            ? Colors.white
                            : AppColors.textSecondary.withAlpha(160),
                    backgroundColor: isCurrent
                        ? AppColors.gold.withAlpha(45)
                        : Colors.transparent,
                  ),
                );
              }),
            ),
          ),
          Row(
            spacing: 10,
            children: [
              Text(
                "$elapsedMin:$elapsedSec",
                style: GoogleFonts.instrumentSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldLight,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 5,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 10,
                    ),
                  ),
                  child: Slider(
                    value: audio.narrationProgress.clamp(0.0, 1.0),
                    onChanged: (v) => audioNotifier.seekNarration(v),
                  ),
                ),
              ),
              Text(
                "$totalMin:$totalSec",
                style: GoogleFonts.instrumentSans(
                  fontSize: 10.5,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLectioDivinaView(Devotional dev) {
    final progress = (60 - _contemplatioSeconds) / 60.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderGold),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "SPEAK LIFE PRO · MONASTIC SCRIPTURE MEDITATION",
                style: GoogleFonts.instrumentSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Four Movements of Lectio Divina",
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 22,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Move unhurriedly through reading, heart reflection, honest prayer, and silent rest in God's presence.",
                style: GoogleFonts.instrumentSans(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildLectioMovementCard(
          roman: "I",
          latinTitle: "Lectio · Sacred Reading",
          subtitle:
              "Read the passage slowly twice. Listen for the phrase that shimmers.",
          prompt: dev.lectioDivina.lectioPrompt,
          accent: AppColors.gold,
        ),
        _buildLectioMovementCard(
          roman: "II",
          latinTitle: "Meditatio · Heart Illumination",
          subtitle: "Ponder how Christ is speaking directly into your life today.",
          prompt: dev.lectioDivina.meditatioPrompt,
          accent: AppColors.emerald,
        ),
        _buildLectioMovementCard(
          roman: "III",
          latinTitle: "Oratio · Intimate Response",
          subtitle:
              "Converse honestly with your Father about what His Word stirred.",
          prompt: dev.lectioDivina.oratioPrompt,
          accent: AppColors.celestialBlue,
        ),
        // Movement IV with Interactive 60s Silent Timer
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.royalPurple.withAlpha(32),
                AppColors.bgCard,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.royalPurple.withAlpha(110)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.royalPurple.withAlpha(40),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "MOVEMENT IV",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: AppColors.royalPurple,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Contemplatio · Silent Rest",
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                dev.lectioDivina.contemplatioPrompt,
                style: GoogleFonts.lora(
                  fontSize: 14.5 * _fontScale,
                  height: 1.55,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              // 60-Second Silent Contemplation Timer Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(80),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 4,
                            backgroundColor: Colors.white12,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.royalPurple,
                            ),
                          ),
                          Text(
                            "${_contemplatioSeconds}s",
                            style: GoogleFonts.dmSerifDisplay(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _contemplatioSeconds == 0
                                ? "Sacred Stillness Complete"
                                : _contemplatioRunning
                                    ? "Resting in Stillness..."
                                    : "60-Second Stillness Timer",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            "“Be still, and know that I am God.”",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.lora(
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: _resetContemplatioTimer,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: AppColors.textTertiary,
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _contemplatioRunning
                            ? Colors.white.withAlpha(24)
                            : AppColors.royalPurple,
                        foregroundColor: _contemplatioRunning
                            ? Colors.white
                            : const Color(0xFF0C0A1A),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _toggleContemplatioTimer,
                      child: Text(
                        _contemplatioRunning ? "Pause" : "Begin",
                        style: GoogleFonts.instrumentSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLectioMovementCard({
    required String roman,
    required String latinTitle,
    required String subtitle,
    required String prompt,
    required Color accent,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withAlpha(32),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "MOVEMENT $roman",
                  style: GoogleFonts.instrumentSans(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  latinTitle,
                  style: GoogleFonts.dmSerifDisplay(
                    fontSize: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.instrumentSans(
              fontSize: 11.5,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            prompt,
            style: GoogleFonts.lora(
              fontSize: 14.5 * _fontScale,
              height: 1.55,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpositionAndWordStudyView(
    Devotional dev,
    AppState state,
    AppStateNotifier notifier,
    int spokenCount,
    bool isCompleted,
  ) {
    final firstParagraph = dev.reflection.paragraphs.first;
    final dropCapLetter = firstParagraph.substring(0, 1);
    final restOfFirstParagraph = firstParagraph.substring(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4. Devotional Exposition with Editorial Drop-Cap (FREE)
        Text(
          dev.reflection.intro,
          style: GoogleFonts.dmSerifDisplay(
            fontSize: 21 * _fontScale,
            height: 1.38,
            color: AppColors.goldLight,
          ),
        ),
        const SizedBox(height: 16),

        // First paragraph with illuminated Drop-Cap
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(right: 12, top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.gold.withAlpha(28),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderGold),
              ),
              child: Text(
                dropCapLetter,
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 34,
                  height: 1.05,
                  color: AppColors.goldLight,
                ),
              ),
            ),
            Expanded(
              child: Text(
                restOfFirstParagraph,
                style: GoogleFonts.lora(
                  fontSize: 15.5 * _fontScale,
                  height: 1.72,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Remaining paragraphs
        ...dev.reflection.paragraphs.skip(1).map((para) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              para,
              style: GoogleFonts.lora(
                fontSize: 15.5 * _fontScale,
                height: 1.72,
                color: AppColors.textPrimary,
              ),
            ),
          );
        }),

        // Closing Thought Callout
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(10),
            borderRadius: BorderRadius.circular(16),
            border: const Border(
              left: BorderSide(color: AppColors.gold, width: 3.5),
            ),
          ),
          child: Text(
            dev.reflection.closingThought,
            style: GoogleFonts.lora(
              fontSize: 14.5 * _fontScale,
              fontStyle: FontStyle.italic,
              height: 1.55,
              color: AppColors.goldLight,
            ),
          ),
        ),

        const SizedBox(height: 24),

        // 5. SPEAK LIFE PRO: Original Hebrew / Greek Word Study Card (Clearly separated & badged)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E1738), AppColors.bgCard],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderGold),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "PRO",
                            style: GoogleFonts.instrumentSans(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0C0A1A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            "ORIGINAL ${dev.wordStudy.language.toUpperCase()} WORD STUDY",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: AppColors.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withAlpha(28),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderGold),
                    ),
                    child: Text(
                      dev.wordStudy.strongsNumber,
                      style: GoogleFonts.instrumentSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    dev.wordStudy.originalWord,
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 32,
                      color: AppColors.goldLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dev.wordStudy.transliteration,
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 20,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          "Pronounced: ${dev.wordStudy.pronunciation}",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 11.5,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(65),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  "Literal Root: “${dev.wordStudy.literalMeaning}”",
                  style: GoogleFonts.instrumentSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.goldLight,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (state.isPremium)
                Text(
                  dev.wordStudy.devotionalInsight,
                  style: GoogleFonts.lora(
                    fontSize: 13.5 * _fontScale,
                    height: 1.55,
                    color: AppColors.textSecondary,
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${dev.wordStudy.devotionalInsight.substring(0, (dev.wordStudy.devotionalInsight.length * 0.48).round())}...",
                      style: GoogleFonts.lora(
                        fontSize: 13.5 * _fontScale,
                        height: 1.55,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.goldLight,
                          side: const BorderSide(color: AppColors.gold),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => const PaywallDialog(),
                          );
                        },
                        icon: const Icon(Icons.lock_open_rounded, size: 15),
                        label: Text(
                          "Unlock Full Lexical Insight & Lectio Divina (Pro)",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // 6. Reflection Question & Practical Action Step (FREE)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.psychology_alt_rounded,
                    size: 16,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "HEART EXAMINATION",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                dev.reflectionQuestion,
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 17 * _fontScale,
                  height: 1.35,
                  color: AppColors.textPrimary,
                ),
              ),
              const Divider(color: Colors.white12, height: 24),
              Row(
                children: [
                  const Icon(
                    Icons.task_alt_rounded,
                    size: 15,
                    color: AppColors.emerald,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "TODAY'S FAITH ACTION",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AppColors.emerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                dev.actionStep,
                style: GoogleFonts.instrumentSans(
                  fontSize: 13.5 * _fontScale,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // 7. Guided Prayer & Evening Examen Companion
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.gold.withAlpha(22),
                AppColors.bgCard,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderGold),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "GUIDED COVENANT PRAYER",
                style: GoogleFonts.instrumentSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dev.prayer.title,
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 20,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "“${dev.prayer.text}”",
                style: GoogleFonts.lora(
                  fontSize: 14.5 * _fontScale,
                  fontStyle: FontStyle.italic,
                  height: 1.6,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // 8. Picture-Backed Speak Life Declarations Section
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Speak Life Declarations",
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 22,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    "$spokenCount of ${dev.declarations.length} spoken aloud today",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: const Color(0xFF0C0A1A),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  useSafeArea: false,
                  builder: (_) => DeclarationStudioModal(devotional: dev),
                );
              },
              icon: const Icon(Icons.graphic_eq_rounded, size: 16),
              label: Text(
                "Studio Mode",
                style: GoogleFonts.instrumentSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...dev.declarations.asMap().entries.map((entry) {
          final idx = entry.key;
          final dec = entry.value;
          final isSpoken = state.isDeclarationSpoken(dev.dayNumber, dec.id);
          final isFav = notifier.isDeclarationFavorite(dev.dayNumber, dec.id);
          final bgUrl =
              backupImages[(dev.dayNumber + idx) % backupImages.length];

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSpoken ? AppColors.gold : Colors.white12,
                width: isSpoken ? 1.3 : 0.9,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      bgUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Container(color: const Color(0xFF17122D)),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF0A0816).withAlpha(170),
                            const Color(0xFF0C0A1A).withAlpha(228),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                notifier.markDeclarationSpoken(
                                  dev.dayNumber,
                                  dec.id,
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(top: 2),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSpoken
                                      ? AppColors.gold
                                      : Colors.black.withAlpha(90),
                                  border: Border.all(
                                    color: isSpoken
                                        ? AppColors.gold
                                        : Colors.white54,
                                    width: 1.5,
                                  ),
                                ),
                                child: isSpoken
                                    ? const Icon(
                                        Icons.check,
                                        size: 15,
                                        color: Color(0xFF0C0A1A),
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    useSafeArea: false,
                                    builder: (_) => DeclarationStudioModal(
                                      devotional: dev,
                                      initialIndex: idx,
                                    ),
                                  );
                                },
                                child: Text(
                                  "“${dec.text}”",
                                  style: GoogleFonts.lora(
                                    fontSize: 14.5 * _fontScale,
                                    height: 1.45,
                                    color: isSpoken
                                        ? AppColors.goldLight
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 36),
                              child: Text(
                                dec.reference,
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => StoryCardDialog(
                                        devotional: dev,
                                        customText: dec.text,
                                        customReference: dec.reference,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withAlpha(135),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderGold,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.image_rounded,
                                          size: 12,
                                          color: AppColors.goldLight,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "Share Picture",
                                          style: GoogleFonts.instrumentSans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.goldLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    notifier.toggleFavoriteDeclaration(
                                      dev.dayNumber,
                                      dec.id,
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      isFav
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      size: 17,
                                      color: isFav
                                          ? AppColors.rose
                                          : Colors.white70,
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
              ),
            ),
          );
        }),

        const SizedBox(height: 24),

        // 9. Personal Reflection Journal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "Personal Reflection Journal",
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 20,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (_noteSavedToast)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Saved to Library ✓",
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emerald,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _noteController,
          maxLines: 4,
          style: GoogleFonts.instrumentSans(
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
          decoration: const InputDecoration(
            hintText:
                "Write your personal prayers, revelations, or reflections from today's reading...",
          ),
          onChanged: (val) => notifier.saveDevotionalNote(dev.dayNumber, val),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              notifier.saveDevotionalNote(dev.dayNumber, _noteController.text);
              FocusScope.of(context).unfocus();
              setState(() => _noteSavedToast = true);
              Future.delayed(const Duration(seconds: 2), () {
                if (mounted) setState(() => _noteSavedToast = false);
              });
            },
            icon: const Icon(
              Icons.check_circle_outline_rounded,
              size: 16,
              color: AppColors.goldLight,
            ),
            label: Text(
              "Save Journal Entry",
              style: GoogleFonts.instrumentSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.goldLight,
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // 10. Complete Today's Devotional Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: isCompleted
                  ? AppColors.emerald
                  : AppColors.gold,
              foregroundColor: const Color(0xFF0C0A1A),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              elevation: 6,
            ),
            icon: Icon(
              isCompleted
                  ? Icons.verified_rounded
                  : Icons.check_circle_outline_rounded,
            ),
            label: Text(
              isCompleted
                  ? "Devotional Completed · Amen"
                  : "Complete Day ${dev.dayNumber} Devotional",
              style: GoogleFonts.instrumentSans(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            onPressed: () {
              HapticFeedback.mediumImpact();
              notifier.toggleDevotionalCompletion(dev.dayNumber);
            },
          ),
        ),
      ],
    );
  }
}
