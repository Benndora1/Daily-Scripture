import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/reminder_service.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/theme_model.dart';
import '../providers/app_state_provider.dart';

/// 3-screen first-launch onboarding flow:
/// 1. Welcome & what Speak Life offers
/// 2. Pick Morning / Evening rhythm + daily reminder time
/// 3. Pick your sacred visual theme
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime(AppState state) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.reminderHour,
        minute: state.reminderMinute,
      ),
    );
    if (picked == null || !mounted) return;
    final notifier = ref.read(appStateProvider.notifier);
    notifier.setReminder(
      enabled: true,
      hour: picked.hour,
      minute: picked.minute,
    );
    final granted = await ReminderService.instance.requestPermissions();
    if (granted) {
      await ReminderService.instance.scheduleDailyReminder(
        hour: picked.hour,
        minute: picked.minute,
        dailyRhythm: ref.read(appStateProvider).dailyRhythm,
      );
    }
  }

  Future<void> _finishOnboarding() async {
    HapticFeedback.mediumImpact();
    final state = ref.read(appStateProvider);
    if (state.reminderEnabled) {
      final granted = await ReminderService.instance.requestPermissions();
      if (granted) {
        await ReminderService.instance.scheduleDailyReminder(
          hour: state.reminderHour,
          minute: state.reminderMinute,
          dailyRhythm: state.dailyRhythm,
        );
      }
    }
    ref.read(appStateProvider.notifier).completeOnboarding();
  }

  void _nextPage() {
    HapticFeedback.selectionClick();
    if (_pageIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final minStr = minute.toString().padLeft(2, '0');
    return '$displayHour:$minStr $period';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final currentTheme = AppThemes.getById(state.selectedThemeId);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: currentTheme.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      spacing: 6,
                      children: List.generate(3, (idx) {
                        final active = idx == _pageIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: active ? 24 : 8,
                          height: 6,
                          decoration: BoxDecoration(
                            color: active
                                ? currentTheme.primaryAccent
                                : Colors.white24,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                    TextButton(
                      onPressed: _finishOnboarding,
                      child: Text(
                        'Skip',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  children: [
                    _buildWelcomeStep(context, currentTheme),
                    _buildRhythmStep(context, state, notifier, currentTheme),
                    _buildThemeStep(context, state, notifier, currentTheme),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentTheme.primaryAccent,
                      foregroundColor: const Color(0xFF0C0A1A),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _nextPage,
                    child: Text(
                      _pageIndex < 2 ? 'Continue' : 'Enter Sanctuary',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0C0A1A),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(BuildContext context, AppThemeOption currentTheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: currentTheme.primaryAccent.withAlpha(32),
              border: Border.all(color: currentTheme.primaryAccent),
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              size: 36,
              color: currentTheme.primaryAccent,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'SPEAK LIFE · DAILY DEVOTIONAL',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: currentTheme.primaryAccent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'A Quiet Sanctuary for Scripture & Spoken Faith',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 14),
          Text(
            'Begin or close each day grounded in God\'s Word, spoken declarations, contemplative breathing, and personal prayer.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          _buildHighlightRow(
            context,
            Icons.record_voice_over_rounded,
            'Speak Life Declarations',
            'Confess scripture aloud with interactive cadence pacing.',
          ),
          _buildHighlightRow(
            context,
            Icons.self_improvement_rounded,
            'Peace Sanctuary & Offline Audio',
            '4-4-6 guided breathing paired with synthesized worship pads.',
          ),
          _buildHighlightRow(
            context,
            Icons.volunteer_activism_rounded,
            'Personal Prayer & Testimony Jar',
            'Track your petitions and remember God\'s faithfulness.',
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightRow(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.gold.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderGold),
            ),
            child: Icon(icon, size: 20, color: AppColors.goldLight),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

  Widget _buildRhythmStep(
    BuildContext context,
    AppState state,
    AppStateNotifier notifier,
    AppThemeOption currentTheme,
  ) {
    final isMorning = state.dailyRhythm == 'morning';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(
            'DAILY RHYTHM & REMINDER',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: currentTheme.primaryAccent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'When do you meet with God?',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 10),
          Text(
            'Choose your primary devotional rhythm and set a gentle daily reminder.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 22),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: _buildRhythmOption(
                  context: context,
                  icon: Icons.wb_sunny_rounded,
                  title: 'Morning',
                  subtitle: '7:00 AM Mercies',
                  selected: isMorning,
                  accent: currentTheme.primaryAccent,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.setRhythm('morning');
                    notifier.setReminder(
                      enabled: state.reminderEnabled,
                      hour: 7,
                      minute: 0,
                    );
                  },
                ),
              ),
              Expanded(
                child: _buildRhythmOption(
                  context: context,
                  icon: Icons.nights_stay_rounded,
                  title: 'Evening',
                  subtitle: '8:00 PM Stillness',
                  selected: !isMorning,
                  accent: currentTheme.primaryAccent,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    notifier.setRhythm('evening');
                    notifier.setReminder(
                      enabled: state.reminderEnabled,
                      hour: 20,
                      minute: 0,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderGold),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_outlined,
                      color: AppColors.goldLight,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Reminder',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            state.reminderEnabled
                                ? 'Scheduled for ${_formatTime(state.reminderHour, state.reminderMinute)}'
                                : 'Gentle daily nudge at your chosen time',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: state.reminderEnabled,
                      activeThumbColor: currentTheme.primaryAccent,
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
                            await ReminderService.instance.scheduleDailyReminder(
                              hour: state.reminderHour,
                              minute: state.reminderMinute,
                              dailyRhythm: state.dailyRhythm,
                            );
                          }
                        } else {
                          await ReminderService.instance.cancelDailyReminder();
                        }
                      },
                    ),
                  ],
                ),
                const Divider(color: Colors.white12, height: 22),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.goldLight,
                      side: const BorderSide(color: AppColors.borderGold),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _pickReminderTime(state),
                    icon: const Icon(Icons.schedule_rounded, size: 18),
                    label: Text(
                      'Pick Time (${_formatTime(state.reminderHour, state.reminderMinute)})',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRhythmOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? accent.withAlpha(32) : AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accent : AppColors.borderSubtle,
            width: selected ? 1.5 : 0.8,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: selected ? accent : AppColors.textSecondary),
            const SizedBox(height: 10),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? accent : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeStep(
    BuildContext context,
    AppState state,
    AppStateNotifier notifier,
    AppThemeOption currentTheme,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(
            'SACRED ATMOSPHERE',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: currentTheme.primaryAccent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose your sanctuary palette',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 10),
          Text(
            'You can switch themes anytime in Sanctuary Settings.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          ...AppThemes.allThemes.where((t) => !t.isPremium).map((themeOption) {
            final isSelected = state.selectedThemeId == themeOption.id;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                notifier.setTheme(themeOption.id);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: themeOption.gradient,
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? themeOption.primaryAccent
                        : Colors.white12,
                    width: isSelected ? 1.8 : 0.8,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: themeOption.primaryAccent,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Color(0xFF0C0A1A),
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            themeOption.name,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            themeOption.description,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
