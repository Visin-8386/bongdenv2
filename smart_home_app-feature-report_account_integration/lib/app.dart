import 'package:flutter/material.dart';
import 'package:smart_home_app/core/constants/app_config.dart';
import 'package:smart_home_app/core/constants/app_routes.dart';
import 'package:smart_home_app/core/services/backend_api_service.dart';
import 'package:smart_home_app/core/theme/app_theme.dart';
import 'package:smart_home_app/features/auth/screens/sign_in_screen.dart';
import 'package:smart_home_app/features/auth/screens/sign_up_screen.dart';
import 'package:smart_home_app/features/home/screens/home_screen.dart';
import 'package:smart_home_app/features/onboarding/screens/splash_screen.dart';
import 'package:smart_home_app/features/onboarding/screens/walkthrough_screen.dart';
import 'package:smart_home_app/features/onboarding/screens/welcome_screen.dart';
import 'package:smart_home_app/features/settings/screens/appearance_screen.dart';
import 'package:smart_home_app/features/settings/screens/settings_screen.dart';

class SmartifyApp extends StatelessWidget {
  const SmartifyApp({super.key});

  static const walkthroughRoute = AppRoutes.walkthrough;
  static const welcomeRoute = AppRoutes.welcome;
  static const signUpRoute = AppRoutes.signUp;
  static const signInRoute = AppRoutes.signIn;
  static const homeRoute = AppRoutes.home;
  static const settingsRoute = AppRoutes.settings;
  static const appearanceRoute = AppRoutes.appearance;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smartify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routes: {
        SmartifyApp.walkthroughRoute: (_) => const WalkthroughScreen(),
        SmartifyApp.welcomeRoute: (_) => const WelcomeScreen(),
        SmartifyApp.signUpRoute: (_) => const SignUpScreen(),
        SmartifyApp.signInRoute: (_) => const SignInScreen(),
        SmartifyApp.homeRoute: (_) => const HomeScreen(),
        SmartifyApp.settingsRoute: (_) => const SettingsScreen(),
        SmartifyApp.appearanceRoute: (_) => const AppearanceScreen(),
      },
      home: const _ServerConnectionGate(),
    );
  }
}

class _ServerConnectionGate extends StatefulWidget {
  const _ServerConnectionGate();

  @override
  State<_ServerConnectionGate> createState() => _ServerConnectionGateState();
}

class _ServerConnectionGateState extends State<_ServerConnectionGate> {
  bool _checking = true;
  bool _reachable = false;

  @override
  void initState() {
    super.initState();
    _checkServer();
  }

  Future<void> _checkServer() async {
    setState(() {
      _checking = true;
    });

    final reachable = await BackendApiService.instance.isServerReachable();
    if (!mounted) {
      return;
    }

    setState(() {
      _reachable = reachable;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_reachable) {
      return const SplashLoadingScreen(nextScreen: WalkthroughScreen());
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 64, color: Color(0xFF3F54DE)),
                const SizedBox(height: 16),
                const Text(
                  'Cannot connect to server',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'App startup is blocked until backend is reachable at ${AppConfig.serverBaseUrl}.',
                  style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _checkServer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3F54DE),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry server connection'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
