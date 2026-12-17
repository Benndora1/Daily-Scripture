import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/theme_model.dart';
import '../providers/app_state_provider.dart';
import '../widgets/audio_player_bar.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'packs_screen.dart';
import 'prayer_wall_screen.dart';
import 'profile_screen.dart';
import 'sanctuary_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  void _selectTab(int idx) {
    if (_currentIndex == idx) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final currentTheme = AppThemes.getById(state.selectedThemeId);

    final pages = [
      HomeScreen(
        onSwitchTab: _selectTab,
      ),
      const PrayerWallScreen(),
      const SanctuaryScreen(),
      const PacksScreen(),
      FavoritesScreen(
        onGoToHome: () => _selectTab(0),
      ),
      const ProfileScreen(),
    ];

    const navItems = [
      _NavSpec(
        label: 'Today',
        icon: Icons.auto_stories_outlined,
        activeIcon: Icons.auto_stories_rounded,
      ),
      _NavSpec(
        label: 'Prayer',
        icon: Icons.volunteer_activism_outlined,
        activeIcon: Icons.volunteer_activism_rounded,
      ),
      _NavSpec(
        label: 'Sanctuary',
        icon: Icons.self_improvement_outlined,
        activeIcon: Icons.self_improvement_rounded,
      ),
      _NavSpec(
        label: 'Series',
        icon: Icons.layers_outlined,
        activeIcon: Icons.layers_rounded,
      ),
      _NavSpec(
        label: 'Library',
        icon: Icons.bookmark_border_rounded,
        activeIcon: Icons.bookmark_rounded,
      ),
      _NavSpec(
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          _selectTab(0);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: currentTheme.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: TweenAnimationBuilder<double>(
            key: ValueKey<int>(_currentIndex),
            tween: Tween<double>(begin: 0.94, end: 1.0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, animVal, child) {
              return Opacity(
                opacity: animVal.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1.0 - animVal) * 80),
                  child: child,
                ),
              );
            },
            child: IndexedStack(
              index: _currentIndex,
              children: pages,
            ),
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            AudioPlayerBar(
              onOpenSanctuary: () => _selectTab(2),
            ),
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B0918).withAlpha(232),
                    border: const Border(
                      top: BorderSide(color: AppColors.borderGold, width: 0.8),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(140),
                        blurRadius: 24,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        children: List.generate(navItems.length, (idx) {
                          final item = navItems[idx];
                          final active = _currentIndex == idx;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _selectTab(idx),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: active
                                      ? currentTheme.primaryAccent.withAlpha(22)
                                      : Colors.transparent,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Top Animated Indicator Pill
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 240,
                                      ),
                                      width: active ? 18 : 0,
                                      height: 2.5,
                                      margin: const EdgeInsets.only(bottom: 5),
                                      decoration: BoxDecoration(
                                        color: currentTheme.primaryAccent,
                                        borderRadius: BorderRadius.circular(2),
                                        boxShadow: active
                                            ? [
                                                BoxShadow(
                                                  color: currentTheme
                                                      .primaryAccent
                                                      .withAlpha(140),
                                                  blurRadius: 6,
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                    Icon(
                                      active ? item.activeIcon : item.icon,
                                      size: 20,
                                      color: active
                                          ? currentTheme.primaryAccent
                                          : AppColors.textTertiary,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.label,
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 10,
                                        fontWeight: active
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        letterSpacing: 0.2,
                                        color: active
                                            ? AppColors.textPrimary
                                            : AppColors.textTertiary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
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
}

class _NavSpec {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavSpec({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
