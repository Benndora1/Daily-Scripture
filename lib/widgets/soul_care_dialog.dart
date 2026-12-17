import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../data/devotionals_data.dart';
import '../models/soul_care_mood.dart';
import '../providers/app_state_provider.dart';
import 'story_card_dialog.dart';

class SoulCareDialog extends ConsumerWidget {
  final SoulCareMood mood;

  const SoulCareDialog({super.key, required this.mood});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDay = ref.watch(appStateProvider).selectedDay;
    final todayDev = getDevotionalForDay(selectedDay);

    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: mood.accentColor.withAlpha(120), width: 1),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 650),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: mood.accentColor.withAlpha(30),
                      border: Border.all(
                        color: mood.accentColor.withAlpha(100),
                      ),
                    ),
                    child: Icon(mood.icon, color: mood.accentColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mood.label,
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 21,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          mood.subtitle,
                          style: GoogleFonts.instrumentSans(
                            fontSize: 12,
                            color: AppColors.textSecondary,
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
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    // Picture-Backed Promises Section
                    Text(
                      "PICTURE VERSES FOR YOUR SOUL",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: mood.accentColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...mood.verses.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final verse = entry.value;
                      final bgUrl =
                          backupImages[(selectedDay + idx) %
                              backupImages.length];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: mood.accentColor.withAlpha(90),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Image.network(
                                  bgUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      Container(color: AppColors.bgCard),
                                ),
                              ),
                              Positioned.fill(
                                child: Container(
                                  color: const Color(
                                    0xFF0A0816,
                                  ).withAlpha(200),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "“${verse.text}”",
                                      style: GoogleFonts.lora(
                                        fontSize: 14.5,
                                        fontStyle: FontStyle.italic,
                                        height: 1.45,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          verse.reference,
                                          style: GoogleFonts.instrumentSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: mood.accentColor,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            showDialog(
                                              context: context,
                                              builder: (_) => StoryCardDialog(
                                                devotional: todayDev,
                                                customText: verse.text,
                                                customReference:
                                                    verse.reference,
                                              ),
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withAlpha(
                                                130,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: mood.accentColor
                                                    .withAlpha(110),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.image_rounded,
                                                  size: 11,
                                                  color: mood.accentColor,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  "Share Picture",
                                                  style: GoogleFonts
                                                      .instrumentSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: mood.accentColor,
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
                      );
                    }),
                    const SizedBox(height: 14),
                    // Pastoral Prayer
                    Text(
                      "PASTORAL PRAYER",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withAlpha(15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderGold),
                      ),
                      child: Text(
                        mood.prayer,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 13.5,
                          height: 1.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Spoken Decree
                    Text(
                      "SPOKEN FAITH DECREE",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: AppColors.emerald,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withAlpha(15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.emerald.withAlpha(80),
                        ),
                      ),
                      child: Text(
                        mood.decree,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                          color: AppColors.emerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mood.accentColor,
                    foregroundColor: const Color(0xFF0C0A1A),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.image_rounded, size: 18),
                  label: Text(
                    "Share Picture Verse Card",
                    style: GoogleFonts.instrumentSans(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => StoryCardDialog(
                        devotional: todayDev,
                        customText: mood.verses.first.text,
                        customReference: mood.verses.first.reference,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
