import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../data/declarations_data.dart';
import '../data/devotionals_data.dart';
import '../providers/app_state_provider.dart';
import '../providers/prayer_wall_provider.dart';
import '../widgets/story_card_dialog.dart';
import 'devotional_reader_screen.dart';
import 'prayer_wall_screen.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  final VoidCallback? onGoToHome;

  const FavoritesScreen({super.key, this.onGoToHome});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  String _tab = 'devotionals'; // 'devotionals' | 'declarations' | 'journals' | 'prayers'
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final prayerState = ref.watch(prayerWallProvider);

    final bookmarkedDevotionals = state.bookmarkedDevotionals
        .map((day) => getDevotionalForDay(day))
        .toList();

    // Collect all favorited declarations from both Devotional declarations and Morning/Evening declarations
    final List<Map<String, dynamic>> favDeclarations = [];
    state.favoriteDeclarations.forEach((dayOfYear, ids) {
      final dev = getDevotionalForDay(dayOfYear);
      final dayDecl = getDayDeclarations(dayOfYear);
      for (final id in ids) {
        final fromDev = dev.declarations.where((d) => d.id == id);
        if (fromDev.isNotEmpty) {
          favDeclarations.add({
            'dayOfYear': dayOfYear,
            'id': id,
            'text': fromDev.first.text,
            'reference': fromDev.first.reference,
            'theme': dev.theme,
          });
          continue;
        }
        final fromMorning = dayDecl.morning.where((d) => d.id == id);
        if (fromMorning.isNotEmpty) {
          favDeclarations.add({
            'dayOfYear': dayOfYear,
            'id': id,
            'text': fromMorning.first.text,
            'reference': fromMorning.first.reference,
            'theme': dayDecl.theme,
          });
          continue;
        }
        final fromEvening = dayDecl.evening.where((d) => d.id == id);
        if (fromEvening.isNotEmpty) {
          favDeclarations.add({
            'dayOfYear': dayOfYear,
            'id': id,
            'text': fromEvening.first.text,
            'reference': fromEvening.first.reference,
            'theme': dayDecl.theme,
          });
        }
      }
    });

    // Collect non-empty personal reflection journals
    final journalEntries = state.devotionalNotes.entries
        .where((e) => e.value.trim().isNotEmpty)
        .map((e) {
          final dev = getDevotionalForDay(e.key);
          return {
            'dayNumber': e.key,
            'note': e.value,
            'devotional': dev,
          };
        })
        .toList();

    final q = _query.trim().toLowerCase();
    final filteredDevotionals = q.isEmpty
        ? bookmarkedDevotionals
        : bookmarkedDevotionals
            .where(
              (d) =>
                  d.title.toLowerCase().contains(q) ||
                  d.theme.toLowerCase().contains(q) ||
                  d.keyVerse.reference.toLowerCase().contains(q) ||
                  d.wordStudy.transliteration.toLowerCase().contains(q),
            )
            .toList();

    final filteredDeclarations = q.isEmpty
        ? favDeclarations
        : favDeclarations
            .where(
              (f) =>
                  (f['text'] as String).toLowerCase().contains(q) ||
                  (f['reference'] as String).toLowerCase().contains(q) ||
                  (f['theme'] as String).toLowerCase().contains(q),
            )
            .toList();

    final filteredJournals = q.isEmpty
        ? journalEntries
        : journalEntries
            .where(
              (j) =>
                  (j['note'] as String).toLowerCase().contains(q) ||
                  (j['devotional'] as dynamic).title.toLowerCase().contains(q),
            )
            .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header & Scrollable 4-Tab Bar (Zero Cramping or Overlap)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SPEAK LIFE · PERSONAL TREASURY',
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Saved Library & Journals',
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 25,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildTabBtn(
                          'devotionals',
                          'Studies (${bookmarkedDevotionals.length})',
                        ),
                        const SizedBox(width: 8),
                        _buildTabBtn(
                          'declarations',
                          'Picture Verses (${favDeclarations.length})',
                        ),
                        const SizedBox(width: 8),
                        _buildTabBtn(
                          'journals',
                          'Journals (${journalEntries.length})',
                        ),
                        const SizedBox(width: 8),
                        _buildTabBtn(
                          'prayers',
                          'Prayers (${prayerState.prayers.length})',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (_tab == 'prayers')
              const Expanded(
                child: PrayerWallScreen(embedded: true),
              )
            else ...[
              // Search input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: TextField(
                  onChanged: (val) => setState(() => _query = val),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 18,
                      color: AppColors.textTertiary,
                    ),
                    hintText: _tab == 'devotionals'
                        ? 'Search saved studies & Greek/Hebrew words...'
                        : _tab == 'declarations'
                            ? 'Search saved picture verses & declarations...'
                            : 'Search personal journal reflections...',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: _tab == 'devotionals'
                    ? (filteredDevotionals.isEmpty
                        ? _buildEmptyState(
                            icon: Icons.bookmark_border_rounded,
                            title: 'No saved studies yet',
                            subtitle:
                                'Tap the Bookmark icon on any devotional or Word Study to preserve it in your treasury.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                            itemCount: filteredDevotionals.length,
                            itemBuilder: (context, idx) {
                              final dev = filteredDevotionals[idx];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DevotionalReaderScreen(
                                        devotional: dev,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.borderGold,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(19),
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: Image.network(
                                            dev.coverImage,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                Container(
                                                  color: AppColors.bgCard,
                                                ),
                                          ),
                                        ),
                                        Positioned.fill(
                                          child: Container(
                                            color: const Color(
                                              0xFF0C0A1A,
                                            ).withAlpha(215),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(18),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      'DAY ${dev.dayNumber} · ${dev.theme.toUpperCase()}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: GoogleFonts
                                                          .instrumentSans(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        letterSpacing: 1.0,
                                                        color: AppColors.gold,
                                                      ),
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () {
                                                      notifier
                                                          .toggleDevotionalBookmark(
                                                        dev.dayNumber,
                                                      );
                                                    },
                                                    child: const Text(
                                                      'Remove',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color:
                                                            AppColors.crimson,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                dev.title,
                                                style:
                                                    GoogleFonts.dmSerifDisplay(
                                                  fontSize: 19,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                '“${dev.keyVerse.text}”',
                                                style: GoogleFonts.lora(
                                                  fontSize: 12.5,
                                                  fontStyle: FontStyle.italic,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 10),
                                              const Text(
                                                'Open Study →',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.gold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ))
                    : _tab == 'declarations'
                        ? (filteredDeclarations.isEmpty
                            ? _buildEmptyState(
                                icon: Icons.favorite_border_rounded,
                                title: 'No saved picture verses yet',
                                subtitle:
                                    'Tap the heart icon on any Speak Life declaration to keep it here.',
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 4, 20, 110),
                                itemCount: filteredDeclarations.length,
                                itemBuilder: (context, idx) {
                                  final item = filteredDeclarations[idx];
                                  final doy = item['dayOfYear'] as int;
                                  final id = item['id'] as int;
                                  final text = item['text'] as String;
                                  final refText = item['reference'] as String;
                                  final theme = item['theme'] as String;
                                  final bgUrl =
                                      backupImages[(doy + id) %
                                          backupImages.length];

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.borderGold,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(19),
                                      child: Stack(
                                        children: [
                                          // Scenic Picture Background
                                          Positioned.fill(
                                            child: Image.network(
                                              bgUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  Container(
                                                    color: AppColors.bgCard,
                                                  ),
                                            ),
                                          ),
                                          Positioned.fill(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    const Color(
                                                      0xFF0A0816,
                                                    ).withAlpha(165),
                                                    const Color(
                                                      0xFF0C0A1A,
                                                    ).withAlpha(225),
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
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        'Day $doy · $theme',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          color: AppColors
                                                              .goldLight,
                                                        ),
                                                      ),
                                                    ),
                                                    GestureDetector(
                                                      onTap: () {
                                                        notifier.setSelectedDay(
                                                          doy,
                                                        );
                                                        widget.onGoToHome
                                                            ?.call();
                                                      },
                                                      child: const Text(
                                                        'Go to day →',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: AppColors.gold,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  '“$text”',
                                                  style: GoogleFonts
                                                      .dmSerifDisplay(
                                                    fontSize: 17,
                                                    height: 1.38,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  refText,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.goldLight,
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                Wrap(
                                                  spacing: 8,
                                                  runSpacing: 8,
                                                  children: [
                                                    _buildActionChip(
                                                      icon: Icons.image_rounded,
                                                      label:
                                                          'Share Picture Verse',
                                                      active: true,
                                                      onTap: () {
                                                        showDialog(
                                                          context: context,
                                                          builder: (_) =>
                                                              StoryCardDialog(
                                                            devotional:
                                                                getDevotionalForDay(
                                                              doy,
                                                            ),
                                                            customText: text,
                                                            customReference:
                                                                refText,
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                    _buildActionChip(
                                                      icon: Icons.favorite,
                                                      label: 'Remove',
                                                      onTap: () {
                                                        notifier
                                                            .toggleFavoriteDeclaration(
                                                          doy,
                                                          id,
                                                        );
                                                      },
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
                                },
                              ))
                        : (filteredJournals.isEmpty
                            ? _buildEmptyState(
                                icon: Icons.edit_note_rounded,
                                title: 'No journal entries yet',
                                subtitle:
                                    'Write personal reflections at the bottom of any devotional reading to build your spiritual journal.',
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 4, 20, 110),
                                itemCount: filteredJournals.length,
                                itemBuilder: (context, idx) {
                                  final item = filteredJournals[idx];
                                  final dayNum = item['dayNumber'] as int;
                                  final note = item['note'] as String;
                                  final dev = getDevotionalForDay(dayNum);

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              DevotionalReaderScreen(
                                            devotional: dev,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: AppColors.bgCard,
                                        borderRadius:
                                            BorderRadius.circular(20),
                                        border: Border.all(
                                          color: AppColors.borderGold,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  'DAY $dayNum JOURNAL · ${dev.theme.toUpperCase()}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts
                                                      .instrumentSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 1.0,
                                                    color: AppColors.gold,
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  notifier.saveDevotionalNote(
                                                    dayNum,
                                                    '',
                                                  );
                                                },
                                                child: const Text(
                                                  'Delete',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: AppColors.crimson,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            dev.title,
                                            style: GoogleFonts.dmSerifDisplay(
                                              fontSize: 18,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withAlpha(65),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.white10,
                                              ),
                                            ),
                                            child: Text(
                                              '“$note”',
                                              style: GoogleFonts.lora(
                                                fontSize: 13.5,
                                                fontStyle: FontStyle.italic,
                                                height: 1.5,
                                                color: AppColors.goldLight,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTabBtn(String key, String label) {
    final active = _tab == key;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _tab = key);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
        decoration: BoxDecoration(
          color: active ? AppColors.gold : Colors.white.withAlpha(10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AppColors.gold : Colors.white12,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.instrumentSans(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? const Color(0xFF0C0A1A) : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withAlpha(25),
                border: Border.all(color: AppColors.borderGold),
              ),
              child: Icon(icon, size: 28, color: AppColors.gold),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 19,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.lora(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? Colors.black.withAlpha(140)
              : Colors.black.withAlpha(90),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? AppColors.gold : Colors.white24,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: active ? AppColors.goldLight : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.goldLight : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
