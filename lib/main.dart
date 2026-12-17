import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/reminder_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_model.dart';
import 'providers/app_state_provider.dart';
import 'providers/shared_preferences_provider.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  // Preload SharedPreferences before runApp so providers hydrate synchronously
  // and early user taps can never overwrite saved state with defaults.
  final prefs = await SharedPreferences.getInstance();
  await ReminderService.instance.initialize();

  // Set system UI overlay style to dark with translucent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const DailyDevotionalApp(),
    ),
  );
}

class DailyDevotionalApp extends ConsumerStatefulWidget {
  const DailyDevotionalApp({super.key});

  @override
  ConsumerState<DailyDevotionalApp> createState() => _DailyDevotionalAppState();
}

class _DailyDevotionalAppState extends ConsumerState<DailyDevotionalApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(appStateProvider.notifier).syncTodayIfRolledOver();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final currentThemeOption = AppThemes.getById(state.selectedThemeId);

    return MaterialApp(
      title: 'Speak Life Devotional',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(currentThemeOption),
      home: state.onboardingCompleted
          ? const MainShell()
          : const OnboardingScreen(),
    );
  }
}
