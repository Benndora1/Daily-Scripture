import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_colors.dart';
import '../data/devotionals_data.dart';
import '../data/spiritual_awakening_data.dart';
import '../providers/app_state_provider.dart';
import 'story_card_dialog.dart';

class FaithManifestationModal extends ConsumerStatefulWidget {
  const FaithManifestationModal({super.key});

  @override
  ConsumerState<FaithManifestationModal> createState() =>
      _FaithManifestationModalState();
}

class _FaithManifestationModalState
    extends ConsumerState<FaithManifestationModal> {
  String _selectedId = 'decree-identity';
  bool _isDecreeing = false;
  final Set<String> _decreedSet = {};
  bool _showExplanation = false;

  void _establishDecree(FaithManifestationDecree decree) {
    HapticFeedback.mediumImpact();
    setState(() {
      _isDecreeing = true;
      _decreedSet.add(decree.id);
    });
    ref.read(appStateProvider.notifier).recordDecreeManifested();

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _isDecreeing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔥 Decree established in heaven and earth! (Job 22:28)'),
          backgroundColor: AppColors.bgCard,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final activeDecree = faithManifestationDecrees.firstWhere(
      (d) => d.id == _selectedId,
      orElse: () => faithManifestationDecrees.first,
    );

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
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
              child: Row(
                children: [
                  Text(activeDecree.icon, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'DIVINE "I AM" CHAMBER',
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
                                color: AppColors.gold.withAlpha(35),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.borderGold),
                              ),
                              child: const Text(
                                'Job 22:28',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Faith Manifestation Decrees',
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 18,
                            color: AppColors.textPrimary,
                          ),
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

            // Realm Selector Strip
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
                itemCount: faithManifestationDecrees.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final decree = faithManifestationDecrees[idx];
                  final isSelected = decree.id == _selectedId;
                  final isDecreed = _decreedSet.contains(decree.id);
                  return Center(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedId = decree.id),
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
                            Text(decree.icon,
                                style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 5),
                            Text(
                              decree.realmTitle.split('&').first.trim(),
                              style: GoogleFonts.instrumentSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.black
                                    : AppColors.textSecondary,
                              ),
                            ),
                            if (isDecreed) ...[
                              const SizedBox(width: 4),
                              Text(
                                '✓',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.black
                                      : AppColors.emerald,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Main Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Active Decree Box
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1B1535), Color(0xFF110E22)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _isDecreeing
                              ? AppColors.goldAccent
                              : AppColors.borderGold,
                          width: _isDecreeing ? 1.8 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✦ ${activeDecree.realmTitle.toUpperCase()}',
                            style: GoogleFonts.instrumentSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                              color: AppColors.gold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '“${activeDecree.decreeText}”',
                            style: GoogleFonts.lora(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                              height: 1.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: activeDecree.declarationTags.map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withAlpha(30),
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppColors.borderGold),
                                ),
                                child: Text(
                                  '#$tag',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.goldLight,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const Divider(color: Colors.white12, height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Anchored in ${activeDecree.scriptureAnchor}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.gold,
                                ),
                              ),
                              const Text(
                                'Law of Faith',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Faith Visualization Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '👁️ FAITH VISUALIZATION',
                            style: GoogleFonts.instrumentSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.royalPurple,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            activeDecree.visualization,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Main Establish Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isDecreeing
                              ? AppColors.warmAmber
                              : AppColors.gold,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: Text(_isDecreeing ? '✨' : '🔥'),
                        label: Text(
                          _isDecreeing
                              ? 'ESTABLISHED IN HEAVEN & EARTH!'
                              : _decreedSet.contains(activeDecree.id)
                                  ? 'RE-ESTABLISH THIS DECREE TODAY'
                                  : 'SPEAK & ESTABLISH DECREE NOW',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        onPressed: _isDecreeing
                            ? null
                            : () => _establishDecree(activeDecree),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Export Story Card Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Text('🎨'),
                        label: const Text(
                          'Create Story Card & Lockscreen Art',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => StoryCardDialog(
                              devotional: getDevotionalForDay(state.selectedDay),
                              customText: activeDecree.decreeText,
                              customReference: activeDecree.scriptureAnchor,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Biblical Basis Accordion
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(6),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            dense: true,
                            title: const Text(
                              '📖 Biblical Foundation of Decreeing',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            trailing: Icon(
                              _showExplanation
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppColors.textTertiary,
                            ),
                            onTap: () => setState(
                              () => _showExplanation = !_showExplanation,
                            ),
                          ),
                          if (_showExplanation)
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                              child: Text(
                                'Job 22:28: "You will also decree a thing, and it will be established for you; so light will shine on your ways."\n\nYour higher identity is your New Creation in Christ (2 Corinthians 5:17), seated far above earthly anxiety (Ephesians 2:6).',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.45,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        '✨ Decrees Established: ${state.manifestedDecrees}  •  🔥 Faith Streak: ${state.streak} Days',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
