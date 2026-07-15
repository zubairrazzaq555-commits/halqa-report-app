import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'features/auth/data/auth_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize SharedPreferences (needed for circle session persistence)
  final prefs = await SharedPreferences.getInstance();

  runApp(
    // Wrap the entire app in a ProviderScope for Riverpod state management.
    // Override sharedPreferencesProvider with the real instance.
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MonthlyReportingApp(),
    ),
  );
}

/// Root application widget.
class MonthlyReportingApp extends ConsumerWidget {
  const MonthlyReportingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Monthly Reporting',
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.lightTheme,

      // Router (now Riverpod-managed with auth redirects)
      routerConfig: router,
    );
  }
}
