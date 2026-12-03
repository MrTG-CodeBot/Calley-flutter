import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/language_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: CalleyApp()));
}

class CalleyApp extends ConsumerStatefulWidget {
  const CalleyApp({super.key});

  @override
  ConsumerState<CalleyApp> createState() => _CalleyAppState();
}

class _CalleyAppState extends ConsumerState<CalleyApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(authProvider.notifier).init());
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return MaterialApp(
      title: 'Calley',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _resolveHome(auth),
    );
  }

  Widget _resolveHome(AuthState auth) {
    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.isAuthenticated) {
      return auth.onboardingDone
          ? const DashboardScreen()
          : const OnboardingScreen();
    }

    if (auth.selectedLanguage == null) {
      return const LanguageScreen();
    }

    return const LoginScreen();
  }
}
