import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dbzile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/utils/auth_user.dart';
import 'package:dbzile/features/auth/presentation/pages/login_page.dart';
import 'package:dbzile/features/home/presentation/pages/home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    // Trigger the fade in animation shortly after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _opacity = 1.0;
      });
    });
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    // Increased duration to 3500ms to allow the animation to play out nicely
    await Future.delayed(const Duration(milliseconds: 3500));
    if (!mounted) return;
    
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    Widget nextScreen;
    if (!hasSeenOnboarding) {
      nextScreen = const OnboardingPage();
    } else {
      final isLoggedIn = AuthUser().isLoggedIn;
      if (isLoggedIn) {
        unawaited(AuthUser().registerDevice());
      }
      nextScreen = isLoggedIn ? const HomePage() : const LoginPage();
    }

    if (!mounted) return;

    // Use a custom PageRouteBuilder for a smooth fade transition to the home screen
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD22831), // Red background matching the design
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: AnimatedOpacity(
            opacity: _opacity,
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeIn,
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
