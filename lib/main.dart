import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_model.dart';
import 'providers/app_state_provider.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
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
    const ProviderScope(
      child: DailyDevotionalApp(),
    ),
  );
}

class DailyDevotionalApp extends ConsumerWidget {
  const DailyDevotionalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final currentThemeOption = AppThemes.getById(state.selectedThemeId);

    return MaterialApp(
      title: 'Speak Life Devotional',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.getTheme(currentThemeOption),
      home: const MainShell(),
    );
  }
}
