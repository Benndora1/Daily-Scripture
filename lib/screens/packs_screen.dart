import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_colors.dart';
import '../data/premium_packs_data.dart';
import '../models/premium_pack.dart';
import '../providers/app_state_provider.dart';
import '../widgets/paywall_dialog.dart';

class PacksScreen extends ConsumerWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                "SPIRITUAL GROWTH PACKS",
                style: GoogleFonts.instrumentSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Multi-Day Themed Journeys",
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 28,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              // Material 3 Weighted Hero Carousel (`CarouselView.weighted`)
              Row(
                spacing: 6,
                children: [
                  const Icon(
                    Icons.view_carousel_rounded,
                    size: 14,
                    color: AppColors.goldLight,
                  ),
                  Text(
                    "FEATURED JOURNEY SPOTLIGHT",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: AppColors.goldLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 205,
                child: CarouselView.weighted(
                  flexWeights: const [7, 2],
                  itemSnapping: true,
                  backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  onTap: (idx) {
                    final pack = samplePremiumPacks[idx];
                    final isUnlocked = !pack.isPremiumOnly ||
                        state.isPremium ||
                        state.unlockedPacks.contains(pack.id);
                    if (!isUnlocked) {
                      showDialog(
                        context: context,
                        builder: (ctx) => const PaywallDialog(),
                      );
                    } else {
                      _showPackDetails(context, pack);
                    }
                  },
                  children: samplePremiumPacks.map((pack) {
                    final isUnlocked = !pack.isPremiumOnly ||
                        state.isPremium ||
                        state.unlockedPacks.contains(pack.id);
                    return Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            pack.accentColor.withAlpha(55),
                            const Color(0xFF141028),
                            const Color(0xFF0B0918),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: pack.accentColor.withAlpha(135),
                          width: 1.1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: pack.accentColor.withAlpha(35),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 5,
                                  children: [
                                    Icon(
                                      pack.icon,
                                      size: 13,
                                      color: pack.accentColor,
                                    ),
                                    Text(
                                      "${pack.durationDays}D SERIES",
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: pack.accentColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isUnlocked
                                    ? Icons.arrow_outward_rounded
                                    : Icons.lock_outline_rounded,
                                size: 16,
                                color: isUnlocked
                                    ? pack.accentColor
                                    : AppColors.goldLight,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pack.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.dmSerifDisplay(
                                  fontSize: 20,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                pack.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.instrumentSans(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            spacing: 6,
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                size: 12,
                                color: pack.accentColor,
                              ),
                              Expanded(
                                child: Text(
                                  isUnlocked
                                      ? "Tap to open ${pack.days.length} sessions"
                                      : "Tap to unlock Patron Series",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: pack.accentColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 22),

              Text(
                "ALL CURATED SERIES",
                style: GoogleFonts.instrumentSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 12),

              // Packs List
              ...samplePremiumPacks.map((pack) {
                final isUnlocked = !pack.isPremiumOnly ||
                    state.isPremium ||
                    state.unlockedPacks.contains(pack.id);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isUnlocked ? pack.accentColor.withAlpha(100) : AppColors.borderSubtle,
                      width: 0.8,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: pack.accentColor.withAlpha(30),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: pack.accentColor.withAlpha(120)),
                            ),
                            child: Row(
                              children: [
                                Icon(pack.icon, size: 14, color: pack.accentColor),
                                const SizedBox(width: 6),
                                Text(
                                  "${pack.durationDays} DAYS",
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: pack.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isUnlocked)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withAlpha(20),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.goldLight),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.lock_rounded, size: 12, color: AppColors.goldLight),
                                  const SizedBox(width: 4),
                                  Text(
                                    "PATRON",
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.goldLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        pack.title,
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 22,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pack.subtitle,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        pack.description,
                        style: GoogleFonts.instrumentSans(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${pack.days.length} Sessions Available",
                            style: GoogleFonts.instrumentSans(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isUnlocked ? pack.accentColor : AppColors.gold,
                              foregroundColor: const Color(0xFF0C0A1A),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              if (!isUnlocked) {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => const PaywallDialog(),
                                );
                              } else {
                                _showPackDetails(context, pack);
                              }
                            },
                            child: Text(
                              isUnlocked ? "Explore Pack" : "Unlock Pack",
                              style: GoogleFonts.instrumentSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showPackDetails(BuildContext context, PremiumPack pack) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: ListView(
                controller: scrollController,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          pack.title,
                          style: GoogleFonts.dmSerifDisplay(
                            fontSize: 22,
                            color: pack.accentColor,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20, color: AppColors.textTertiary),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  Text(
                    pack.subtitle,
                    style: GoogleFonts.instrumentSans(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    "DAILY CURRICULUM",
                    style: GoogleFonts.instrumentSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...pack.days.map((day) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: pack.accentColor.withAlpha(30),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "Day ${day.day}",
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: pack.accentColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  day.title,
                                  style: GoogleFonts.instrumentSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "“${day.scripture}”",
                            style: GoogleFonts.lora(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "— ${day.scriptureRef}",
                            style: GoogleFonts.instrumentSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: pack.accentColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            day.content,
                            style: GoogleFonts.instrumentSans(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
