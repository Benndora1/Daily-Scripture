import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/bible_translations.dart';
import '../core/services/reminder_service.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/theme_model.dart';
import '../data/devotionals_data.dart';
import '../providers/app_state_provider.dart';
import '../widgets/paywall_dialog.dart';
import 'devotional_reader_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);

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
                "SANCTUARY SETTINGS",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.4, color: AppColors.gold),
              ),
              const SizedBox(height: 4),
              Text(
                "Preferences & Milestones",
                style: Theme.of(context).textTheme.displayLarge?.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 18),

              // Patron Pass Membership Banner + Instant Pro Mode Switch
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: state.isPremium
                        ? [AppColors.emerald.withAlpha(40), AppColors.bgCard]
                        : [AppColors.gold.withAlpha(35), AppColors.bgCard],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: state.isPremium ? AppColors.emerald : AppColors.gold,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (state.isPremium ? AppColors.emerald : AppColors.gold)
                                .withAlpha(40),
                          ),
                          child: Icon(
                            state.isPremium
                                ? Icons.verified_rounded
                                : Icons.workspace_premium_rounded,
                            color: state.isPremium ? AppColors.emerald : AppColors.gold,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.isPremium
                                    ? "Speak Life Patron Active"
                                    : "Speak Life Patron Pass",
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.isPremium
                                    ? "All themes, soundscapes & 365 days unlocked"
                                    : "Unlock full 365 days, audio and all themes",
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (!state.isPremium)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: const Color(0xFF0C0A1A),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape:
                                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => const PaywallDialog(),
                              );
                            },
                            child: Text(
                              "Upgrade",
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                    if (kDebugMode) ...[
                      const Divider(color: Colors.white12, height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "Instant Pro Testing Mode (Debug)",
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                            ),
                          ),
                          Switch(
                            value: state.isPremium,
                            activeThumbColor: AppColors.emerald,
                            onChanged: (val) => notifier.setPremium(val),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Spiritual Journey Stats
              Text(
                "SPIRITUAL MILESTONES",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppColors.gold),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceAround,
                  children: [
                    _buildStat(context, "🔥 ${state.streak}", "Current Streak"),
                    _buildStat(context, "🏆 ${state.longestStreak}", "Best Streak"),
                    _buildStat(context, "📖 ${state.completedDevotionals.length}", "Completed"),
                    _buildStat(context, "🗣️ ${state.manifestedDecrees}", "Decrees"),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Daily Devotional Reminder (tied to Morning / Evening Rhythm)
              Text(
                "DAILY DEVOTIONAL REMINDER",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppColors.gold),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderGold),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_outlined,
                          size: 20,
                          color: AppColors.goldLight,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.dailyRhythm == 'evening'
                                    ? "Evening Stillness Reminder"
                                    : "Morning Mercies Reminder",
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                state.reminderEnabled
                                    ? "Daily at ${_formatReminderTime(state.reminderHour, state.reminderMinute)} (${state.dailyRhythm})"
                                    : "Off · Tap to schedule a daily devotional nudge",
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Semantics(
                          toggled: state.reminderEnabled,
                          label: 'Toggle daily devotional reminder',
                          child: Switch(
                            value: state.reminderEnabled,
                            activeThumbColor: AppColors.gold,
                            onChanged: (enabled) async {
                              notifier.setReminder(
                                enabled: enabled,
                                hour: state.reminderHour,
                                minute: state.reminderMinute,
                              );
                              if (enabled) {
                                final granted = await ReminderService.instance
                                    .requestPermissions();
                                if (granted) {
                                  await ReminderService.instance
                                      .scheduleDailyReminder(
                                    hour: state.reminderHour,
                                    minute: state.reminderMinute,
                                    dailyRhythm: state.dailyRhythm,
                                  );
                                }
                              } else {
                                await ReminderService.instance
                                    .cancelDailyReminder();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white12, height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'morning',
                              label: Text('Morning'),
                              icon: Icon(Icons.wb_sunny_outlined, size: 15),
                            ),
                            ButtonSegment(
                              value: 'evening',
                              label: Text('Evening'),
                              icon: Icon(Icons.nights_stay_outlined, size: 15),
                            ),
                          ],
                          selected: {state.dailyRhythm},
                          onSelectionChanged: (sel) async {
                            final rhythm = sel.first;
                            notifier.setRhythm(rhythm);
                            if (state.reminderEnabled) {
                              await ReminderService.instance
                                  .scheduleDailyReminder(
                                hour: state.reminderHour,
                                minute: state.reminderMinute,
                                dailyRhythm: rhythm,
                              );
                            }
                          },
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.goldLight,
                            side: const BorderSide(color: AppColors.borderGold),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                hour: state.reminderHour,
                                minute: state.reminderMinute,
                              ),
                            );
                            if (picked == null) return;
                            notifier.setReminder(
                              enabled: true,
                              hour: picked.hour,
                              minute: picked.minute,
                            );
                            final granted = await ReminderService.instance
                                .requestPermissions();
                            if (granted) {
                              await ReminderService.instance
                                  .scheduleDailyReminder(
                                hour: picked.hour,
                                minute: picked.minute,
                                dailyRhythm: state.dailyRhythm,
                              );
                            }
                          },
                          icon: const Icon(Icons.schedule_rounded, size: 16),
                          label: Text(
                            _formatReminderTime(
                              state.reminderHour,
                              state.reminderMinute,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Offline Devotional Library Manager
              Text(
                "OFFLINE DEVOTIONAL LIBRARY",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppColors.gold),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: state.offlineDownloaded
                            ? AppColors.emerald.withAlpha(35)
                            : AppColors.gold.withAlpha(30),
                      ),
                      child: Icon(
                        state.offlineDownloaded
                            ? Icons.offline_pin_rounded
                            : Icons.cloud_download_outlined,
                        color: state.offlineDownloaded ? AppColors.emerald : AppColors.goldLight,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.offlineDownloaded
                                ? "365-Day Library Cached Offline"
                                : "Download All 365 Devotionals",
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            "Read devotionals, prayers & synthesized audio without internet",
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        notifier.setOfflineDownloaded(!state.offlineDownloaded);
                      },
                      child: Text(
                        state.offlineDownloaded ? "Ready" : "Download",
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: state.offlineDownloaded ? AppColors.emerald : AppColors.goldLight),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Theme Picker
              Text(
                "SANCTUARY THEME",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppColors.gold),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: AppThemes.allThemes.map((theme) {
                    final isSelected = state.selectedThemeId == theme.id;
                    final isLocked = theme.isPremium && !state.isPremium;

                    return GestureDetector(
                      onTap: () {
                        if (isLocked) {
                          showDialog(
                            context: context,
                            builder: (ctx) => const PaywallDialog(),
                          );
                        } else {
                          notifier.setTheme(theme.id);
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(12),
                        width: 130,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: theme.gradient),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? theme.primaryAccent : Colors.white12,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: theme.primaryAccent,
                                  ),
                                ),
                                if (isLocked)
                                  const Icon(Icons.lock_rounded,
                                      size: 12, color: AppColors.goldLight),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              theme.name,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: isSelected ? theme.primaryAccent : Colors.white),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 24),

              // Preferred Bible Translation
              Text(
                "PREFERRED BIBLE TRANSLATION",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppColors.gold),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    children: BibleTranslation.values.map((t) {
                      final isSelected = state.preferredTranslation == t;
                      return ListTile(
                        dense: true,
                        title: Text(
                          "${t.key} • ${t.fullName}",
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? AppColors.goldLight : AppColors.textPrimary),
                        ),
                        subtitle: Text(
                          t.description,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textTertiary),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check, color: AppColors.gold, size: 18)
                            : null,
                        onTap: () => notifier.setTranslation(t),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Bookmarked Devotionals
              if (state.bookmarkedDevotionals.isNotEmpty) ...[
                Text(
                  "BOOKMARKED DEVOTIONALS",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppColors.gold),
                ),
                const SizedBox(height: 10),
                ...state.bookmarkedDevotionals.map((dayNum) {
                  final dev = getDevotionalForDay(dayNum);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.bookmark, color: AppColors.gold, size: 20),
                        title: Text(
                          dev.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
                        ),
                        subtitle: Text(
                          "Day $dayNum • ${dev.theme}",
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded,
                            size: 12, color: AppColors.textTertiary),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (ctx) => DevotionalReaderScreen(devotional: dev)),
                          );
                        },
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),
              ],

              // App Version & About
              Center(
                child: Column(
                  children: [
                    Text(
                      "Speak Life Daily Devotional",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Flutter Edition • Version 1.0.0",
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatReminderTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:${minute.toString().padLeft(2, '0')} $period';
  }

  Widget _buildStat(BuildContext context, String val, String label) {
    return Column(
      children: [
        Text(
          val,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
