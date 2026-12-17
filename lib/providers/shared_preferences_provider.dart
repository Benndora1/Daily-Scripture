import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Synchronous access to [SharedPreferences], initialized in `main()` before
/// `runApp()` so providers hydrate immediately with zero startup race condition.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);
