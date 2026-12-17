import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_colors.dart';
import '../data/devotionals_data.dart';
import '../providers/app_state_provider.dart';
import '../screens/devotional_reader_screen.dart';
import 'paywall_dialog.dart';

class CalendarModal extends ConsumerStatefulWidget {
  const CalendarModal({super.key});

  @override
  ConsumerState<CalendarModal> createState() => _CalendarModalState();
}

class _CalendarModalState extends ConsumerState<CalendarModal> {
  late int _viewMonth;
  late int _viewYear;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _dayAbbrs = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _viewMonth = now.month;
    _viewYear = now.year;
  }

  int _dayOfYear(DateTime date) {
    final utcDate = DateTime.utc(date.year, date.month, date.day);
    final utcStart = DateTime.utc(date.year, 1, 1);
    return utcDate.difference(utcStart).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final notifier = ref.read(appStateProvider.notifier);
    final now = DateTime.now();
    final todayDayOfYear = _dayOfYear(now);

    final firstOfMonth = DateTime(_viewYear, _viewMonth, 1);
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;
    final firstDow = firstOfMonth.weekday % 7; // Sunday = 0

    final selectedDev = getDevotionalForDay(state.selectedDay);
    final isSelectedDone =
        state.completedDevotionals.contains(state.selectedDay);

    return Dialog(
      backgroundColor: AppColors.bgDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.borderGold, width: 1),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CALENDAR',
                        style: GoogleFonts.instrumentSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: AppColors.gold,
                        ),
                      ),
                      Text(
                        '365 Days of Devotion',
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 22,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Month switcher
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _viewMonth > 1
                        ? () => setState(() => _viewMonth--)
                        : null,
                    icon: const Icon(Icons.chevron_left, color: AppColors.gold),
                  ),
                  Text(
                    '${_monthNames[_viewMonth - 1]} $_viewYear',
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: _viewMonth < 12
                        ? () => setState(() => _viewMonth++)
                        : null,
                    icon:
                        const Icon(Icons.chevron_right, color: AppColors.gold),
                  ),
                ],
              ),

              // Weekday headers
              Row(
                children: _dayAbbrs
                    .map(
                      (d) => Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),

              // Days Grid
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: firstDow + daysInMonth,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                        ),
                        itemBuilder: (context, idx) {
                          if (idx < firstDow) {
                            return const SizedBox.shrink();
                          }
                          final dayNum = idx - firstDow + 1;
                          final date = DateTime(_viewYear, _viewMonth, dayNum);
                          final doy = _dayOfYear(date);
                          final isToday = doy == todayDayOfYear;
                          final isSelected = doy == state.selectedDay;
                          final isDone =
                              state.completedDevotionals.contains(doy);

                          return GestureDetector(
                            onTap: () => notifier.setSelectedDay(doy),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.gold.withAlpha(70)
                                    : isToday
                                        ? AppColors.gold.withAlpha(30)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.gold
                                      : isToday
                                          ? AppColors.borderGold
                                          : Colors.transparent,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$dayNum',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected || isToday
                                          ? AppColors.goldLight
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                  if (isDone)
                                    Container(
                                      margin: const EdgeInsets.only(top: 2),
                                      width: 5,
                                      height: 5,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.gold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      // Selected Day Preview Card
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'DAY ${state.selectedDay} • ${selectedDev.theme.toUpperCase()}',
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.gold,
                                  ),
                                ),
                                if (isSelectedDone)
                                  const Text(
                                    'Completed ✓',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.emerald,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              selectedDev.title,
                              style: GoogleFonts.dmSerifDisplay(
                                fontSize: 19,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '“${selectedDev.keyVerse.text}” — ${selectedDev.keyVerse.reference}',
                              style: GoogleFonts.lora(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.gold,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.menu_book_rounded,
                                    size: 16),
                                label: Text(
                                  'Read Day ${state.selectedDay} Devotional →',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                                onPressed: () {
                                  if (state.selectedDay > 7 &&
                                      !state.isPremium &&
                                      state.selectedDay != todayDayOfYear) {
                                    showDialog(
                                      context: context,
                                      builder: (_) => const PaywallDialog(),
                                    );
                                    return;
                                  }
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DevotionalReaderScreen(
                                        devotional: selectedDev,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
