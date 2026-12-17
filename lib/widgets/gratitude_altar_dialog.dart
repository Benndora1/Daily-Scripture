import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_state_provider.dart';

class GratitudeAltarDialog extends ConsumerStatefulWidget {
  const GratitudeAltarDialog({super.key});

  @override
  ConsumerState<GratitudeAltarDialog> createState() => _GratitudeAltarDialogState();
}

class _GratitudeAltarDialogState extends ConsumerState<GratitudeAltarDialog> {
  final _c1 = TextEditingController();
  final _c2 = TextEditingController();
  final _c3 = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _c1.dispose();
    _c2.dispose();
    _c3.dispose();
    super.dispose();
  }

  void _submit() {
    final items = [_c1.text, _c2.text, _c3.text].where((t) => t.trim().isNotEmpty).toList();
    if (items.isNotEmpty) {
      ref.read(appStateProvider.notifier).addGratitudeEntry(items);
      setState(() => _submitted = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);

    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.borderGold, width: 0.8),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Altar Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gold.withAlpha(30),
                      border: Border.all(color: AppColors.gold.withAlpha(100)),
                    ),
                    child: const Icon(Icons.local_fire_department_rounded,
                        color: AppColors.gold, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "THE GRATITUDE ALTAR",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: AppColors.goldLight,
                          ),
                        ),
                        Text(
                          "Offer up a sacrifice of praise (Hebrews 13:15)",
                          style: GoogleFonts.instrumentSans(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: AppColors.textTertiary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Expanded(
                child: _submitted
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline_rounded,
                                color: AppColors.emerald, size: 54),
                            const SizedBox(height: 16),
                            Text(
                              "Gratitude Placed on the Altar",
                              style: GoogleFonts.dmSerifDisplay(
                                fontSize: 22,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "“Enter his gates with thanksgiving and his courts with praise.”",
                              style: GoogleFonts.lora(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.gold,
                                foregroundColor: const Color(0xFF0C0A1A),
                              ),
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Return to Sanctuary"),
                            ),
                          ],
                        ),
                      )
                    : ListView(
                        children: [
                          Text(
                            "What 3 blessings or mercies are you presenting to the Lord today?",
                            style: GoogleFonts.instrumentSans(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildGratitudeField(_c1, "1. A blessing I saw today..."),
                          const SizedBox(height: 10),
                          _buildGratitudeField(_c2, "2. A person or answered prayer..."),
                          const SizedBox(height: 10),
                          _buildGratitudeField(_c3, "3. God's faithfulness that carried me..."),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: const Color(0xFF0C0A1A),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: _submit,
                            child: Text(
                              "Place on Altar",
                              style: GoogleFonts.instrumentSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Past Altars list
                          if (state.gratitudeEntries.isNotEmpty) ...[
                            Text(
                              "RECENT ALTAR OFFERINGS",
                              style: GoogleFonts.instrumentSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: AppColors.gold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...state.gratitudeEntries.take(3).map((entry) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(8),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DateFormat.yMMMd().format(entry.date),
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 11,
                                        color: AppColors.goldLight,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    ...entry.items.map((it) => Text(
                                          "• $it",
                                          style: GoogleFonts.instrumentSans(
                                            fontSize: 12,
                                            color: AppColors.textPrimary,
                                          ),
                                        )),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGratitudeField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: GoogleFonts.instrumentSans(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.instrumentSans(fontSize: 13, color: AppColors.textTertiary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}
