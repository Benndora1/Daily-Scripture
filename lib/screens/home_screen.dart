import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../core/constants/bible_translations.dart';
import '../core/theme/app_colors.dart';
import '../data/declarations_data.dart';
import '../data/devotionals_data.dart';
import '../data/premium_packs_data.dart';
import '../data/soul_care_data.dart';
import '../models/declaration.dart';
import '../models/devotional.dart';
import '../providers/app_state_provider.dart';
import '../providers/audio_provider.dart';
import '../providers/prayer_wall_provider.dart';
import '../widgets/add_prayer_dialog.dart';
import '../widgets/breathing_sanctuary_modal.dart';
import '../widgets/calendar_modal.dart';
import '../widgets/declaration_studio_modal.dart';
import '../widgets/faith_manifestation_modal.dart';
import '../widgets/gratitude_altar_dialog.dart';
import '../widgets/paywall_dialog.dart';
import '../widgets/soul_care_dialog.dart';
import '../widgets/story_card_dialog.dart';
import 'devotional_reader_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final void Function(int)? onSwitchTab;

  const HomeScreen({super.key, this.onSwitchTab});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedThemeFilter = 'All';
  String _tierFilter = 'all'; // 'all' | 'free' | 'pro'

  final List<String> _themes = const [
    'All',
    'Identity in Christ',
    'Strength & Courage',
    'Peace & Rest',
    'Healing & Wholeness',
    'Abundance & Provision',
    'Hope & Renewal',
    "God's Faithfulness",
  ];

  int _todayDayOfYear() {
    final now = DateTime.now();
    return now.difference(DateTime(now.year, 1, 1)).inDays + 1;
  }

  String _greetingSubtitle() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'GOOD MORNING';
    if (hour < 17) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }

  void _openProFeatureOrPaywall({
    required BuildContext context,
    required bool isPremium,
    required VoidCallback onOpenFeature,
  }) {
    HapticFeedback.selectionClick();
    if (isPremium) {
      onOpenFeature();
    } else {
      showDialog(
        context: context,
        builder: (_) => const PaywallDialog(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final audio = ref.watch(audioProvider);
    final audioNotifier = ref.read(audioProvider.notifier);
    final prayerWall = ref.watch(prayerWallProvider);

    final actualToday = _todayDayOfYear();
    final todayDevotional = getDevotionalForDay(state.selectedDay);
    final dayDeclarations = getDayDeclarations(state.selectedDay);
    final isEvening = state.dailyRhythm == 'evening';

    final isCompleted = state.completedDevotionals.contains(
      todayDevotional.dayNumber,
    );
    final isBookmarked = state.bookmarkedDevotionals.contains(
      todayDevotional.dayNumber,
    );
    final isNarrationPlaying =
        audio.activeNarrationDay == todayDevotional.dayNumber &&
        audio.isNarrating;

    final localizedKeyVerse = getLocalizedVerseText(
      todayDevotional.keyVerse.reference,
      todayDevotional.keyVerse.text,
      state.preferredTranslation,
    );

    final spokenTodayList =
        state.spokenDeclarations[todayDevotional.dayNumber] ?? const [];
    final spokenCount = spokenTodayList.length;
    final totalDecsToday = todayDevotional.declarations.length;

    // 4-Pillar Daily Covenant Rhythm progress calculation
    final pillarWordDone = isCompleted;
    final pillarSpeakDone = spokenCount > 0;
    final pillarStillnessDone =
        state.totalMeditationMinutes > 45 || audio.isPlaying;
    final pillarAltarDone = state.gratitudeEntries.isNotEmpty;
    final completedPillarsCount = [
      pillarWordDone,
      pillarSpeakDone,
      pillarStillnessDone,
      pillarAltarDone,
    ].where((done) => done).length;

    final filteredDevotionals = _selectedThemeFilter == 'All'
        ? curatedDevotionals
        : curatedDevotionals
              .where((d) => d.theme == _selectedThemeFilter)
              .toList();

    final savedTotalCount =
        state.bookmarkedDevotionals.length +
        state.totalFavoriteDeclarationsCount +
        state.devotionalNotes.length;

    final showFreeSection = _tierFilter == 'all' || _tierFilter == 'free';
    final showProSection = _tierFilter == 'all' || _tierFilter == 'pro';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 125),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Clean "Speak Life" App Header (Zero Overlap)
              _buildSpeakLifeHeader(
                context: context,
                state: state,
                savedTotalCount: savedTotalCount,
              ),

              const SizedBox(height: 14),

              // 2. Interactive 7-Day Week Strip
              _buildWeekStrip(
                state: state,
                notifier: notifier,
                actualToday: actualToday,
              ),

              const SizedBox(height: 16),

              // 3. Normal (Free) vs Speak Life Pro Mode Filter Bar
              _buildTierSeparationTabs(state),

              const SizedBox(height: 18),

              // ============================================================
              // PART A: NORMAL (FREE) DAILY FEATURES
              // ============================================================
              if (showFreeSection) ...[
                _buildSectionDividerBadge(
                  icon: Icons.wb_sunny_outlined,
                  label: "DAILY ESSENTIALS · FREE FOR EVERYONE",
                  color: AppColors.emerald,
                ),
                const SizedBox(height: 10),

                // A1. Picture-Backed Hero Devotional & Verse Card
                _buildHeroDevotionalCard(
                  context: context,
                  state: state,
                  notifier: notifier,
                  audioNotifier: audioNotifier,
                  todayDevotional: todayDevotional,
                  dayDeclarations: dayDeclarations,
                  localizedKeyVerse: localizedKeyVerse,
                  isEvening: isEvening,
                  isCompleted: isCompleted,
                  isBookmarked: isBookmarked,
                  isNarrationPlaying: isNarrationPlaying,
                ),

                const SizedBox(height: 18),

                // A2. Picture-Backed Speak Life Declarations Section
                _buildPictureDeclarationsSection(
                  context: context,
                  state: state,
                  notifier: notifier,
                  todayDevotional: todayDevotional,
                  spokenCount: spokenCount,
                  totalDecsToday: totalDecsToday,
                ),

                const SizedBox(height: 18),

                // A3. 2x2 Daily Practices Checklist (No 4-column cramping!)
                _buildDailyPractices2x2Card(
                  context: context,
                  state: state,
                  notifier: notifier,
                  todayDevotional: todayDevotional,
                  isEvening: isEvening,
                  completedPillarsCount: completedPillarsCount,
                  pillarWordDone: pillarWordDone,
                  pillarSpeakDone: pillarSpeakDone,
                  pillarStillnessDone: pillarStillnessDone,
                  pillarAltarDone: pillarAltarDone,
                  spokenCount: spokenCount,
                  totalDecsToday: totalDecsToday,
                ),

                const SizedBox(height: 18),

                // A4. Free Community Prayer Wall & Gratitude Altar Quick Row
                _buildFreeCommunityRow(
                  context: context,
                  state: state,
                  activePrayersCount: prayerWall.activePrayers.length,
                  answeredPrayersCount: prayerWall.answeredTestimonies.length,
                ),

                const SizedBox(height: 20),

                // A5. Soul Care Prescription Strip ("How is your soul feeling?")
                _buildSoulCarePrescriptionSection(context),

                const SizedBox(height: 22),

                // A6. Explore Daily Devotionals Grid
                _buildExploreDevotionalsSection(
                  context: context,
                  state: state,
                  notifier: notifier,
                  filteredDevotionals: filteredDevotionals,
                ),
              ],

              if (showFreeSection && showProSection) const SizedBox(height: 28),

              // ============================================================
              // PART B: SPEAK LIFE PRO SUITE (CLEARLY SEPARATED)
              // ============================================================
              if (showProSection) ...[
                _buildSpeakLifeProSuiteSection(
                  context: context,
                  state: state,
                  notifier: notifier,
                  todayDevotional: todayDevotional,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpeakLifeHeader({
    required BuildContext context,
    required AppState state,
    required int savedTotalCount,
  }) {
    final formattedDate = DateFormat('EEE, MMM d').format(DateTime.now());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
                      "${_greetingSubtitle()} · ${formattedDate.toUpperCase()}",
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
              const SizedBox(height: 2),
              Text(
                "Speak Life",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 28,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Streak Pill
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            showDialog(
              context: context,
              builder: (_) => const CalendarModal(),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.gold.withAlpha(24),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderGold),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 14,
                  color: AppColors.warmAmber,
                ),
                const SizedBox(width: 4),
                Text(
                  "${state.streak}d",
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.goldLight,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        // Saved Library Quick Icon
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onSwitchTab?.call(4);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bookmark_rounded,
                  size: 14,
                  color: AppColors.goldLight,
                ),
                if (savedTotalCount > 0) ...[
                  const SizedBox(width: 3),
                  Text(
                    "$savedTotalCount",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        // Pro Status Pill
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            showDialog(
              context: context,
              builder: (_) => const PaywallDialog(),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: state.isPremium
                  ? AppColors.emerald.withAlpha(35)
                  : AppColors.gold.withAlpha(35),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: state.isPremium
                    ? AppColors.emerald
                    : AppColors.borderGold,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  state.isPremium
                      ? Icons.verified_rounded
                      : Icons.workspace_premium_rounded,
                  size: 13,
                  color: state.isPremium
                      ? AppColors.emerald
                      : AppColors.goldLight,
                ),
                const SizedBox(width: 4),
                Text(
                  state.isPremium ? "PRO" : "UPGRADE",
                  style: GoogleFonts.instrumentSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: state.isPremium
                        ? AppColors.emerald
                        : AppColors.goldLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeekStrip({
    required AppState state,
    required AppStateNotifier notifier,
    required int actualToday,
  }) {
    final now = DateTime.now();
    final startDay = (state.selectedDay - 3).clamp(1, 359);
    final days = List.generate(7, (i) => startDay + i);
    const weekdayLabels = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

    return Column(
      children: [
        if (state.selectedDay != actualToday)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "Viewing Day ${state.selectedDay} of 365",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.setSelectedDay(actualToday);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderGold),
                    ),
                    child: Text(
                      "Back to Today →",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: days.map((dayNum) {
            final isSelected = state.selectedDay == dayNum;
            final isToday = dayNum == actualToday;
            final isDone = state.completedDevotionals.contains(dayNum);
            final dateForDay = DateTime(now.year, 1, 1).add(
              Duration(days: dayNum - 1),
            );
            final weekdayStr = weekdayLabels[dateForDay.weekday % 7];

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  notifier.setSelectedDay(dayNum);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 2.5),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Color(0xFFD8B568), Color(0xFFB38B3D)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          )
                        : null,
                    color: isSelected ? null : AppColors.bgCard,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.goldLight
                          : isToday
                              ? AppColors.gold.withAlpha(140)
                              : AppColors.borderSubtle,
                      width: isSelected ? 1.3 : 0.8,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        weekdayStr,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? const Color(0xFF0C0A1A)
                              : AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "$dayNum",
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 14,
                          color: isSelected
                              ? const Color(0xFF0C0A1A)
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 4.5,
                        height: 4.5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDone
                              ? (isSelected
                                    ? const Color(0xFF0C0A1A)
                                    : AppColors.emerald)
                              : isToday
                                  ? AppColors.gold
                                  : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTierSeparationTabs(AppState state) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          _buildTierTabItem(
            id: 'all',
            label: 'All View',
            icon: Icons.dashboard_customize_rounded,
          ),
          _buildTierTabItem(
            id: 'free',
            label: 'Free Daily',
            icon: Icons.wb_sunny_outlined,
          ),
          _buildTierTabItem(
            id: 'pro',
            label: state.isPremium ? 'Speak Life Pro ✓' : 'Speak Life Pro ✦',
            icon: Icons.workspace_premium_rounded,
            isProTab: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTierTabItem({
    required String id,
    required String label,
    required IconData icon,
    bool isProTab = false,
  }) {
    final active = _tierFilter == id;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _tierFilter = id);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            color: active
                ? (isProTab ? AppColors.gold : Colors.white.withAlpha(22))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 13,
                color: active
                    ? (isProTab
                          ? const Color(0xFF0C0A1A)
                          : AppColors.goldLight)
                    : (isProTab ? AppColors.gold : AppColors.textTertiary),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: active
                        ? (isProTab
                              ? const Color(0xFF0C0A1A)
                              : AppColors.textPrimary)
                        : (isProTab
                              ? AppColors.goldLight
                              : AppColors.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionDividerBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withAlpha(24),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withAlpha(90)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.instrumentSans(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 1,
            color: color.withAlpha(35),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroDevotionalCard({
    required BuildContext context,
    required AppState state,
    required AppStateNotifier notifier,
    required AudioNotifier audioNotifier,
    required Devotional todayDevotional,
    required DayDeclarationData dayDeclarations,
    required String localizedKeyVerse,
    required bool isEvening,
    required bool isCompleted,
    required bool isBookmarked,
    required bool isNarrationPlaying,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.borderGold, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(135),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          children: [
            // Scenic Picture Background with Shared-Element Hero Transition
            Positioned.fill(
              child: Hero(
                tag: 'devotional-hero-${todayDevotional.dayNumber}',
                child: Image.network(
                  todayDevotional.coverImage,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(todayDevotional.gradientStart),
                          Color(todayDevotional.gradientEnd),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Multi-stop Dark Vignette so Text Never Clashes with Photo
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF0C0A1A).withAlpha(105),
                      const Color(0xFF0C0A1A).withAlpha(205),
                      const Color(0xFF0C0A1A).withAlpha(246),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.42, 1.0],
                  ),
                ),
              ),
            ),

            // Card Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Badges Row (Expanded on left so it NEVER overlaps right buttons)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withAlpha(42),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.borderGold),
                              ),
                              child: Text(
                                "DAY ${todayDevotional.dayNumber} · ${todayDevotional.theme.toUpperCase()}",
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(130),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: Text(
                                todayDevotional.readTime,
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Picture Verse Share Button
                      GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => StoryCardDialog(
                              devotional: todayDevotional,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(140),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderGold),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.image_rounded,
                                size: 13,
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
                      const SizedBox(width: 6),
                      // Bookmark Button
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          notifier.toggleDevotionalBookmark(
                            todayDevotional.dayNumber,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withAlpha(140),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 16,
                            color: isBookmarked
                                ? AppColors.goldLight
                                : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Devotional Title & Subtitle
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DevotionalReaderScreen(
                            devotional: todayDevotional,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          todayDevotional.title,
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 26,
                            height: 1.15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          todayDevotional.subtitle,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 13,
                            height: 1.4,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Key Scripture Box (Translation selector on its own row to prevent any collision)
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(125),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isEvening
                            ? const Color(0xFF818CF8).withAlpha(90)
                            : Colors.white12,
                      ),
                    ),
                    child: isEvening
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.nights_stay_rounded,
                                    size: 14,
                                    color: Color(0xFFA5B4FC),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      "EVENING EXAMEN & NIGHT SCRIPTURE",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.1,
                                        color: const Color(0xFFA5B4FC),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                todayDevotional.eveningExamen.reflectionPrompt,
                                style: GoogleFonts.lora(
                                  fontSize: 13.5,
                                  fontStyle: FontStyle.italic,
                                  height: 1.45,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Night Confession: “${dayDeclarations.evening.first.text}” (${dayDeclarations.evening.first.reference})",
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      todayDevotional.keyVerse.reference
                                          .toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.1,
                                        color: AppColors.gold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Bible Translation Pills
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: BibleTranslation.values.map((t) {
                                      final active =
                                          state.preferredTranslation == t;
                                      return GestureDetector(
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          notifier.setTranslation(t);
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.only(
                                            left: 4,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: active
                                                ? AppColors.gold
                                                : Colors.white.withAlpha(14),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            t.key,
                                            style: GoogleFonts.instrumentSans(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                              color: active
                                                  ? const Color(0xFF0C0A1A)
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "“$localizedKeyVerse”",
                                style: GoogleFonts.lora(
                                  fontSize: 14.5,
                                  fontStyle: FontStyle.italic,
                                  height: 1.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 16),

                  // Bottom CTA Row: Begin Reading + Audio Listen + Complete
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: const Color(0xFF0C0A1A),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 4,
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DevotionalReaderScreen(
                                  devotional: todayDevotional,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.menu_book_rounded, size: 17),
                          label: Text(
                            "Read Today's Devotional",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Listen Audio Button
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          audioNotifier.toggleDevotionalNarration(
                            dayNumber: todayDevotional.dayNumber,
                            title: todayDevotional.title,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isNarrationPlaying
                                ? AppColors.gold
                                : Colors.white.withAlpha(16),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: isNarrationPlaying
                                  ? AppColors.goldLight
                                  : Colors.white24,
                            ),
                          ),
                          child: Icon(
                            isNarrationPlaying
                                ? Icons.pause_rounded
                                : Icons.headphones_rounded,
                            size: 19,
                            color: isNarrationPlaying
                                ? const Color(0xFF0C0A1A)
                                : AppColors.goldLight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Mark Complete Toggle
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          notifier.toggleDevotionalCompletion(
                            todayDevotional.dayNumber,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppColors.emerald.withAlpha(35)
                                : Colors.white.withAlpha(16),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: isCompleted
                                  ? AppColors.emerald
                                  : Colors.white24,
                            ),
                          ),
                          child: Icon(
                            isCompleted
                                ? Icons.verified_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 19,
                            color: isCompleted
                                ? AppColors.emerald
                                : AppColors.textSecondary,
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
    );
  }

  Widget _buildPictureDeclarationsSection({
    required BuildContext context,
    required AppState state,
    required AppStateNotifier notifier,
    required Devotional todayDevotional,
    required int spokenCount,
    required int totalDecsToday,
  }) {
    final previewDeclarations = todayDevotional.declarations.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderGold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.graphic_eq_rounded,
                          size: 14,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            "SPEAK LIFE DECLARATIONS",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: AppColors.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Picture Verses to Speak & Share",
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 21,
                        color: AppColors.textPrimary,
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
                    horizontal: 12,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  showDialog(
                    context: context,
                    useSafeArea: false,
                    builder: (_) => DeclarationStudioModal(
                      devotional: todayDevotional,
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: Text(
                  "Studio ($spokenCount/$totalDecsToday)",
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Material 3 Weighted Hero Carousel (`CarouselView.weighted`) for Swipeable Picture Declarations
          SizedBox(
            height: 148,
            child: CarouselView.weighted(
              flexWeights: const [7, 2],
              itemSnapping: true,
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              onTap: (idx) {
                HapticFeedback.lightImpact();
                showDialog(
                  context: context,
                  useSafeArea: false,
                  builder: (_) => DeclarationStudioModal(
                    devotional: todayDevotional,
                    initialIndex: idx,
                  ),
                );
              },
              children: todayDevotional.declarations.asMap().entries.map((e) {
                final idx = e.key;
                final dec = e.value;
                final isSpoken = state.isDeclarationSpoken(
                  todayDevotional.dayNumber,
                  dec.id,
                );
                final bgUrl =
                    backupImages[(todayDevotional.dayNumber + idx) %
                        backupImages.length];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        bgUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Container(color: const Color(0xFF17122D)),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF0A0816).withAlpha(140),
                              const Color(0xFF0C0A1A).withAlpha(235),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    dec.reference.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                      color: AppColors.goldLight,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isSpoken
                                      ? Icons.verified_rounded
                                      : Icons.mic_none_rounded,
                                  size: 15,
                                  color: isSpoken
                                      ? AppColors.emerald
                                      : AppColors.goldLight,
                                ),
                              ],
                            ),
                            Text(
                              "“${dec.text}”",
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.lora(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                height: 1.35,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              isSpoken
                                  ? "✓ Spoken · Tap for Studio"
                                  : "Tap to Speak in Studio →",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.instrumentSans(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: isSpoken
                                    ? AppColors.emerald
                                    : AppColors.gold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          // Picture-backed Declaration Cards
          ...previewDeclarations.asMap().entries.map((entry) {
            final idx = entry.key;
            final dec = entry.value;
            final isSpoken = state.isDeclarationSpoken(
              todayDevotional.dayNumber,
              dec.id,
            );
            final isFav = notifier.isDeclarationFavorite(
              todayDevotional.dayNumber,
              dec.id,
            );
            final bgUrl =
                backupImages[(todayDevotional.dayNumber + idx) %
                    backupImages.length];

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
                    // Scenic Picture Background behind every declaration card
                    Positioned.fill(
                      child: Image.network(
                        bgUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Container(color: const Color(0xFF17122D)),
                      ),
                    ),
                    // Dark Vignette Overlay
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
                      padding: const EdgeInsets.all(14),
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
                                    todayDevotional.dayNumber,
                                    dec.id,
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  width: 22,
                                  height: 22,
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
                                          size: 14,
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
                                        devotional: todayDevotional,
                                        initialIndex: idx,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "“${dec.text}”",
                                    style: GoogleFonts.lora(
                                      fontSize: 14,
                                      height: 1.42,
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
                                padding: const EdgeInsets.only(left: 34),
                                child: Text(
                                  dec.reference,
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldLight,
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Share Picture Verse Button
                                  GestureDetector(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => StoryCardDialog(
                                          devotional: todayDevotional,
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
                                        color: Colors.black.withAlpha(130),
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
                                  // Save Favorite Heart
                                  GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      notifier.toggleFavoriteDeclaration(
                                        todayDevotional.dayNumber,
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

          if (todayDevotional.declarations.length > 4)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Center(
                child: TextButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      useSafeArea: false,
                      builder: (_) => DeclarationStudioModal(
                        devotional: todayDevotional,
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.auto_awesome_motion_rounded,
                    size: 15,
                    color: AppColors.goldLight,
                  ),
                  label: Text(
                    "Open All ${todayDevotional.declarations.length} Picture Declarations in Studio →",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldLight,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDailyPractices2x2Card({
    required BuildContext context,
    required AppState state,
    required AppStateNotifier notifier,
    required Devotional todayDevotional,
    required bool isEvening,
    required int completedPillarsCount,
    required bool pillarWordDone,
    required bool pillarSpeakDone,
    required bool pillarStillnessDone,
    required bool pillarAltarDone,
    required int spokenCount,
    required int totalDecsToday,
  }) {
    final progress = completedPillarsCount / 4.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row with Expanded Left Column so it NEVER overlaps Morning/Evening Switcher
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "DAILY SPIRITUAL RHYTHM",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "$completedPillarsCount of 4 Daily Practices Complete",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.instrumentSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Morning / Evening Segmented Pill
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(90),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        notifier.setRhythm('morning');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: !isEvening
                              ? AppColors.gold
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          "Morning",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: !isEvening
                                ? const Color(0xFF0C0A1A)
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        notifier.setRhythm('evening');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isEvening
                              ? const Color(0xFF818CF8)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          "Evening",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isEvening
                                ? const Color(0xFF0C0A1A)
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: Colors.white.withAlpha(16),
              valueColor: AlwaysStoppedAnimation<Color>(
                completedPillarsCount == 4
                    ? AppColors.emerald
                    : AppColors.gold,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 2x2 Grid of Daily Practices (spacious, zero text overlap)
          Row(
            children: [
              Expanded(
                child: _buildPracticeTile(
                  numeral: "01",
                  title: "Daily Word",
                  status: pillarWordDone ? "Completed ✓" : "Read Devotional",
                  isDone: pillarWordDone,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DevotionalReaderScreen(
                          devotional: todayDevotional,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPracticeTile(
                  numeral: "02",
                  title: "Speak Life",
                  status: "$spokenCount/$totalDecsToday Spoken",
                  isDone: pillarSpeakDone,
                  onTap: () {
                    showDialog(
                      context: context,
                      useSafeArea: false,
                      builder: (_) => DeclarationStudioModal(
                        devotional: todayDevotional,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildPracticeTile(
                  numeral: "03",
                  title: "Stillness & Breath",
                  status: "${state.totalMeditationMinutes}m Anchored",
                  isDone: pillarStillnessDone,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const BreathingSanctuaryModal(),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPracticeTile(
                  numeral: "04",
                  title: "Gratitude Altar",
                  status: "${state.gratitudeEntries.length} Praise Stones",
                  isDone: pillarAltarDone,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const GratitudeAltarDialog(),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPracticeTile({
    required String numeral,
    required String title,
    required String status,
    required bool isDone,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isDone
              ? AppColors.emerald.withAlpha(22)
              : Colors.white.withAlpha(8),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDone
                ? AppColors.emerald.withAlpha(110)
                : Colors.white.withAlpha(18),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? AppColors.emerald.withAlpha(35)
                    : AppColors.gold.withAlpha(25),
              ),
              child: Text(
                numeral,
                style: GoogleFonts.instrumentSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isDone ? AppColors.emerald : AppColors.goldLight,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isDone ? AppColors.emerald : AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isDone
                  ? Icons.check_circle_rounded
                  : Icons.chevron_right_rounded,
              size: 16,
              color: isDone ? AppColors.emerald : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFreeCommunityRow({
    required BuildContext context,
    required AppState state,
    required int activePrayersCount,
    required int answeredPrayersCount,
  }) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (widget.onSwitchTab != null) {
                widget.onSwitchTab!(1);
              } else {
                showDialog(
                  context: context,
                  builder: (_) => const AddPrayerDialog(),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.emerald.withAlpha(80)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(
                        Icons.volunteer_activism_rounded,
                        size: 18,
                        color: AppColors.emerald,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withAlpha(28),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "FREE",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Prayer Wall & Jar",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "$activePrayersCount Active · $answeredPrayersCount Answered",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => const GratitudeAltarDialog(),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderGold),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: AppColors.goldLight,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withAlpha(28),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "FREE",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.goldLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Gratitude Altar",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${state.gratitudeEntries.length} Praise Stones Raised",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // SPEAK LIFE PRO SUITE SECTION (CLEARLY SEPARATED FROM NORMAL FEATURES)
  // ============================================================================
  Widget _buildSpeakLifeProSuiteSection({
    required BuildContext context,
    required AppState state,
    required AppStateNotifier notifier,
    required Devotional todayDevotional,
  }) {
    final isPro = state.isPremium;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1333), Color(0xFF0E0B1E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isPro ? AppColors.emerald.withAlpha(130) : AppColors.gold,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pro Suite Header with Instant Pro Toggle / Unlock Button
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isPro ? AppColors.emerald : AppColors.gold).withAlpha(
                    35,
                  ),
                ),
                child: Icon(
                  isPro
                      ? Icons.verified_rounded
                      : Icons.workspace_premium_rounded,
                  size: 20,
                  color: isPro ? AppColors.emerald : AppColors.goldLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPro
                          ? "SPEAK LIFE PRO · UNLOCKED"
                          : "SPEAK LIFE PRO · DEEP STUDY SUITE",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.instrumentSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: isPro ? AppColors.emerald : AppColors.gold,
                      ),
                    ),
                    Text(
                      "Lexical Word Study, Lectio Divina & Series",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 19,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (!isPro) {
                    showDialog(
                      context: context,
                      builder: (_) => const PaywallDialog(),
                    );
                  } else {
                    notifier.setPremium(false);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isPro ? AppColors.emerald : AppColors.gold,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    isPro ? "PRO ACTIVE" : "UNLOCK PRO",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0C0A1A),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // PRO FEATURE 1: Original Hebrew / Greek Lexical Word Study
          GestureDetector(
            onTap: () => _openProFeatureOrPaywall(
              context: context,
              isPremium: isPro,
              onOpenFeature: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DevotionalReaderScreen(
                      devotional: todayDevotional,
                    ),
                  ),
                );
              },
            ),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(85),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderGold),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      todayDevotional.wordStudy.originalWord,
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 22,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildProBadge(isPro),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                "${todayDevotional.wordStudy.language.toUpperCase()} ROOT · ${todayDevotional.wordStudy.strongsNumber}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.gold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "${todayDevotional.wordStudy.transliteration} — “${todayDevotional.wordStudy.literalMeaning}”",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isPro ? Icons.chevron_right_rounded : Icons.lock_rounded,
                    size: 18,
                    color: AppColors.goldLight,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // PRO FEATURE 2 & 3: Guided Lectio Divina + Divine Decrees (2-Column Row)
          Row(
            children: [
              Expanded(
                child: _buildProBentoCard(
                  isPro: isPro,
                  title: "Lectio Divina",
                  subtitle: "4-Step Monastic Guide & 60s Timer",
                  icon: Icons.self_improvement_rounded,
                  accent: AppColors.royalPurple,
                  onTap: () => _openProFeatureOrPaywall(
                    context: context,
                    isPremium: isPro,
                    onOpenFeature: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DevotionalReaderScreen(
                            devotional: todayDevotional,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildProBentoCard(
                  isPro: isPro,
                  title: "Divine Decrees",
                  subtitle: "${state.manifestedDecrees} Established (Job 22:28)",
                  icon: Icons.record_voice_over_rounded,
                  accent: AppColors.goldLight,
                  onTap: () => _openProFeatureOrPaywall(
                    context: context,
                    isPremium: isPro,
                    onOpenFeature: () {
                      showDialog(
                        context: context,
                        builder: (_) => const FaithManifestationModal(),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // PRO FEATURE 4: Multi-Day Discipleship Series Carousel
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildProBadge(isPro),
                  const SizedBox(width: 6),
                  Text(
                    "MULTI-DAY FAITH PACKS",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => widget.onSwitchTab?.call(3),
                child: Text(
                  "All Packs →",
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.goldLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: samplePremiumPacks.map((pack) {
                final packUnlocked =
                    !pack.isPremiumOnly ||
                    isPro ||
                    state.unlockedPacks.contains(pack.id);
                return GestureDetector(
                  onTap: () => widget.onSwitchTab?.call(3),
                  child: Container(
                    width: 205,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(85),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: pack.accentColor.withAlpha(80),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              pack.icon,
                              color: pack.accentColor,
                              size: 18,
                            ),
                            Row(
                              children: [
                                if (!packUnlocked)
                                  const Padding(
                                    padding: EdgeInsets.only(right: 4),
                                    child: Icon(
                                      Icons.lock_rounded,
                                      size: 12,
                                      color: AppColors.goldLight,
                                    ),
                                  ),
                                Text(
                                  "${pack.durationDays} DAYS",
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: pack.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          pack.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 15.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pack.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProBadge(bool isPro) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isPro
            ? AppColors.emerald.withAlpha(35)
            : AppColors.gold.withAlpha(35),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        "PRO",
        style: GoogleFonts.instrumentSans(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          color: isPro ? AppColors.emerald : AppColors.goldLight,
        ),
      ),
    );
  }

  Widget _buildProBentoCard({
    required bool isPro,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(85),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withAlpha(75)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 18, color: accent),
                Row(
                  children: [
                    if (!isPro)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.lock_rounded,
                          size: 12,
                          color: AppColors.goldLight,
                        ),
                      ),
                    _buildProBadge(isPro),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.instrumentSans(
                fontSize: 10.5,
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSoulCarePrescriptionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "SCRIPTURE PRESCRIPTION · FREE",
          style: GoogleFonts.instrumentSans(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
            color: AppColors.gold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          "How is your soul feeling right now?",
          style: GoogleFonts.dmSerifDisplay(
            fontSize: 20,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: soulCareMoods.map((mood) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    showDialog(
                      context: context,
                      builder: (_) => SoulCareDialog(mood: mood),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: mood.accentColor.withAlpha(85),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: mood.accentColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          mood.label,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildExploreDevotionalsSection({
    required BuildContext context,
    required AppState state,
    required AppStateNotifier notifier,
    required List<Devotional> filteredDevotionals,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "DAILY DEVOTIONAL ARCHIVE",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Explore Devotionals",
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => const CalendarModal(),
                );
              },
              child: Text(
                "365 Calendar →",
                style: GoogleFonts.instrumentSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldLight,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _themes.map((theme) {
              final active = _selectedThemeFilter == theme;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedThemeFilter = theme),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.gold
                          : Colors.white.withAlpha(10),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: active
                            ? AppColors.gold
                            : AppColors.borderSubtle,
                      ),
                    ),
                    child: Text(
                      theme,
                      style: GoogleFonts.instrumentSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: active
                            ? const Color(0xFF0C0A1A)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredDevotionals.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.02,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, idx) {
            final dev = filteredDevotionals[idx];
            final isDone = state.completedDevotionals.contains(dev.dayNumber);
            final isSaved = state.bookmarkedDevotionals.contains(dev.dayNumber);

            return GestureDetector(
              onTap: () {
                notifier.setSelectedDay(dev.dayNumber);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DevotionalReaderScreen(devotional: dev),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      dev.coverImage,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) =>
                          Container(color: const Color(0xFF1A1535)),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withAlpha(55),
                            Colors.black.withAlpha(230),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 9,
                      left: 9,
                      right: 9,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(145),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "Day ${dev.dayNumber}",
                              style: GoogleFonts.instrumentSans(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldLight,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              if (isDone)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 15,
                                  color: AppColors.emerald,
                                ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => notifier.toggleDevotionalBookmark(
                                  dev.dayNumber,
                                ),
                                child: Icon(
                                  isSaved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  size: 16,
                                  color: isSaved
                                      ? AppColors.goldLight
                                      : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 11,
                      left: 11,
                      right: 11,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dev.theme.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppColors.gold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dev.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.dmSerifDisplay(
                              fontSize: 14.5,
                              height: 1.15,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
