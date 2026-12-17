import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/prayer_request.dart';
import '../providers/prayer_wall_provider.dart';
import '../widgets/add_prayer_dialog.dart';

class PrayerWallScreen extends ConsumerWidget {
  final bool embedded;

  const PrayerWallScreen({super.key, this.embedded = false});

  void _openAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const AddPrayerDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallState = ref.watch(prayerWallProvider);
    final notifier = ref.read(prayerWallProvider.notifier);
    final filtered = wallState.filteredPrayers;
    final totalPrayersLifted = wallState.prayers.fold<int>(
      0,
      (sum, p) => sum + p.prayedCount,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        top: !embedded,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, embedded ? 4 : 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header Row with prominent "+ New Petition" button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "SPEAK LIFE · PHILIPPIANS 4:6",
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.3, color: AppColors.gold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "My Prayers & Testimony Jar",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 4,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text(
                      "New Petition",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: () => _openAddDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3-Column Summary Banner (Active Petitions | Answered in Jar | Prayers Lifted)
              Row(
                children: [
                  _buildSummaryBox(
                    context,
                    "${wallState.activePrayers.length}",
                    "Active Petitions",
                    false,
                  ),
                  const SizedBox(width: 8),
                  _buildSummaryBox(
                    context,
                    "${wallState.answeredTestimonies.length} 🎉",
                    "Answered in Jar",
                    true,
                  ),
                  const SizedBox(width: 8),
                  _buildSummaryBox(
                    context,
                    "$totalPrayersLifted",
                    "Prayers Lifted",
                    false,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // View Mode Toggle (Active Petitions vs Testimony Jar)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => notifier.toggleViewMode(false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: !wallState.showTestimoniesOnly
                                ? AppColors.gold
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "Active Petitions (${wallState.activePrayers.length})",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: !wallState.showTestimoniesOnly
                                  ? Colors.black
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => notifier.toggleViewMode(true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: wallState.showTestimoniesOnly
                                ? AppColors.gold
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("🍯 ", style: TextStyle(fontSize: 12)),
                              Flexible(
                                child: Text(
                                  "Testimony Jar (${wallState.answeredTestimonies.length})",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: wallState.showTestimoniesOnly
                                        ? Colors.black
                                        : AppColors.textSecondary,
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

              const SizedBox(height: 12),

              // Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text("All"),
                      selected: wallState.selectedCategory == null,
                      selectedColor: AppColors.gold.withAlpha(60),
                      backgroundColor: AppColors.bgCard,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: wallState.selectedCategory == null
                            ? AppColors.goldLight
                            : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: wallState.selectedCategory == null
                            ? AppColors.gold
                            : AppColors.borderSubtle,
                      ),
                      onSelected: (_) => notifier.selectCategory(null),
                    ),
                    const SizedBox(width: 8),
                    ...PrayerCategory.values.map((cat) {
                      final isSelected = wallState.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat.label),
                          selected: isSelected,
                          selectedColor: AppColors.gold.withAlpha(60),
                          backgroundColor: AppColors.bgCard,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? AppColors.goldLight
                                : AppColors.textSecondary,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.gold
                                : AppColors.borderSubtle,
                          ),
                          onSelected: (_) => notifier.selectCategory(cat),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // List of Prayers / Testimonies
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                wallState.showTestimoniesOnly ? "🍯" : "🙏",
                                style: const TextStyle(fontSize: 40),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                wallState.showTestimoniesOnly
                                    ? "No answered prayers in this filter yet"
                                    : "No active petitions in this filter",
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                wallState.showTestimoniesOnly
                                    ? "When God answers your prayers, mark them answered to preserve a golden stone of testimony in your jar."
                                    : "“Do not be anxious about anything, but in every situation, by prayer and petition, with thanksgiving, present your requests to God.”",
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontStyle: FontStyle.italic, color: AppColors.textTertiary),
                              ),
                              if (!wallState.showTestimoniesOnly) ...[
                                const SizedBox(height: 14),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.gold,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text(
                                    "Add Your First Request",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onPressed: () => _openAddDialog(context),
                                ),
                              ],
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 130),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final prayer = filtered[index];
                          return _buildPrayerCard(context, prayer, notifier);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryBox(
    BuildContext context,
    String value,
    String label,
    bool highlight,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: highlight
              ? AppColors.gold.withAlpha(22)
              : Colors.white.withAlpha(10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: highlight ? AppColors.borderGold : Colors.white12,
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: highlight ? AppColors.gold : AppColors.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: highlight ? AppColors.goldLight : AppColors.textTertiary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerCard(
    BuildContext context,
    PrayerRequest prayer,
    PrayerWallNotifier notifier,
  ) {
    Color categoryColor;
    switch (prayer.category) {
      case PrayerCategory.healing:
        categoryColor = AppColors.emerald;
        break;
      case PrayerCategory.family:
        categoryColor = AppColors.warmAmber;
        break;
      case PrayerCategory.finances:
        categoryColor = AppColors.celestialBlue;
        break;
      case PrayerCategory.guidance:
        categoryColor = AppColors.royalPurple;
        break;
      case PrayerCategory.personal:
        categoryColor = AppColors.gold;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: prayer.isAnswered
              ? AppColors.emerald.withAlpha(120)
              : AppColors.borderGold,
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: categoryColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: categoryColor.withAlpha(120)),
                    ),
                    child: Text(
                      prayer.category.label.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.0, color: categoryColor),
                    ),
                  ),
                  if (prayer.isAnswered)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withAlpha(30),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: AppColors.emerald.withAlpha(100)),
                      ),
                      child: const Text(
                        "Answered 🎉",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emerald,
                        ),
                      ),
                    ),
                ],
              ),
              Text(
                DateFormat.yMMMd().format(prayer.createdAt),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            prayer.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
          ),
          if (prayer.notes != null && prayer.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              "“${prayer.notes!}”",
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontStyle: FontStyle.italic, color: AppColors.textSecondary),
            ),
          ],
          if (prayer.isAnswered && prayer.testimonyNote != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.gold.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderGold),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TESTIMONY OF GOD'S FAITHFULNESS",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: AppColors.goldAccent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "“${prayer.testimonyNote!}”",
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontStyle: FontStyle.italic, color: AppColors.goldLight),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                "Prayed ${prayer.prayedCount}x",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gold,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!prayer.isAnswered) ...[
                    GestureDetector(
                      onTap: () {
                        notifier.incrementPrayed(prayer.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Prayed for "${prayer.title}" (${prayer.prayedCount + 1}x) 🙏',
                            ),
                            duration: const Duration(milliseconds: 1200),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withAlpha(30),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderGold),
                        ),
                        child: const Text(
                          "🙏 Prayed Today",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.goldLight,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () =>
                          _promptAnsweredTestimony(context, prayer, notifier),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withAlpha(25),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.emerald.withAlpha(100),
                          ),
                        ),
                        child: const Text(
                          "✓ Answered",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.emerald,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Delete prayer',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 17,
                      color: AppColors.textTertiary,
                    ),
                    onPressed: () => notifier.deletePrayer(prayer.id),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _promptAnsweredTestimony(
    BuildContext context,
    PrayerRequest prayer,
    PrayerWallNotifier notifier,
  ) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Praise God for His Answer!",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.emerald),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "How did God answer this prayer? Share a brief testimony for your Testimony Jar:",
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText:
                    "e.g., God opened the door with supernatural peace and provision!",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              "Cancel",
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              notifier.markAnswered(prayer.id, controller.text);
              Navigator.pop(ctx);
            },
            child: const Text(
              "Save to Testimony Jar 🍯",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
