import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_state_provider.dart';

class PaywallDialog extends ConsumerWidget {
  const PaywallDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.borderGold, width: 1.2),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              // Header
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 20, color: AppColors.textTertiary),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withAlpha(25),
                  border: Border.all(color: AppColors.gold.withAlpha(120)),
                ),
                child: const Icon(Icons.workspace_premium_rounded, color: AppColors.gold, size: 36),
              ),
              const SizedBox(height: 14),
              Text(
                "Speak Life Patron",
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 24,
                  color: AppColors.goldLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Deepen your communion with unlimited sanctuary access",
                style: GoogleFonts.instrumentSans(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Feature perks
              Expanded(
                child: ListView(
                  children: [
                    _buildPerk(
                      Icons.headphones_rounded,
                      "Spoken Audio & Ambient Soundscapes",
                      "Full access to studio narrations and relaxing audio generators",
                    ),
                    _buildPerk(
                      Icons.menu_book_rounded,
                      "Complete 365-Day Devotion Library",
                      "Unlock all upcoming days, search past reflections, and study deep scriptures",
                    ),
                    _buildPerk(
                      Icons.palette_rounded,
                      "Sacred Visual Themes",
                      "Unlock Celestial Midnight, Olive Grove, Royal Amethyst, and Desert Solitude",
                    ),
                    _buildPerk(
                      Icons.cloud_download_rounded,
                      "Full Offline Sanctuary",
                      "Carry your devotionals and prayers into remote areas without internet",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              // Pricing Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.gold.withAlpha(30), AppColors.goldLight.withAlpha(10)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Annual Patron Pass",
                          style: GoogleFonts.instrumentSans(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          "7-Day Free Trial • Then \$39.99/year",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 12,
                            color: AppColors.goldLight,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "\$3.33/mo",
                      style: GoogleFonts.instrumentSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // CTA Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: const Color(0xFF0C0A1A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    ref.read(appStateProvider.notifier).setPremium(true);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            "Welcome to Speak Life Patron! All sanctuary features unlocked."),
                        backgroundColor: AppColors.bgCard,
                      ),
                    );
                  },
                  child: Text(
                    "Start 7-Day Free Trial",
                    style: GoogleFonts.instrumentSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Cancel anytime in settings. No commitments.",
                style: GoogleFonts.instrumentSans(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPerk(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
