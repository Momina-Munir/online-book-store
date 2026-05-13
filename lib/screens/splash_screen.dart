// ============================================================
// FILE: lib/screens/splash_screen.dart
// PROJECT: E-Kitaab – AI-Powered Online Book Store
// SCREEN 1 OF 7: Splash Screen
// DESCRIPTION: Entry screen with animated logo and branding.
//              Auto-navigates to Login screen after 3 seconds.
// STATE MANAGEMENT: Riverpod (via ProviderScope in main.dart)
// NAVIGATION: GoRouter (navigates to '/login')
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Animation controller for the logo fade + scale effect
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller with 1.5s duration
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Fade in from 0 → 1
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    // Scale up from 0.6 → 1.0 for a "pop" entrance
    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    // Tagline slides up from below
    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
      ),
    );

    // Start animations immediately
    _animationController.forward();

    // Navigate to Login screen after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      // Check if widget is still mounted before navigating
      if (mounted) {
        context.go('/login'); // GoRouter navigation
      }
    });
  }

  @override
  void dispose() {
    // Always dispose animation controllers to prevent memory leaks
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── Background: Deep Teal gradient (brand color) ──────────────
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF004D40), // Deep Teal
              Color(0xFF00695C), // Mid Teal
              Color(0xFF00897B), // Light Teal
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // ── Animated Logo Section ─────────────────────────────
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Transform.scale(
                      scale: _scaleAnimation.value,
                      child: child,
                    ),
                  );
                },
                child: _buildLogoSection(),
              ),

              const SizedBox(height: 24),

              // ── Animated App Name ─────────────────────────────────
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Transform.translate(
                      offset: Offset(0, _slideAnimation.value),
                      child: child,
                    ),
                  );
                },
                child: _buildBrandingText(),
              ),

              const Spacer(flex: 3),

              // ── Loading Indicator at bottom ───────────────────────
              _buildLoadingIndicator(),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ── Widget: Circular Logo with Book Icon ──────────────────────────
  Widget _buildLogoSection() {
    return Container(
      width: 130,
      height: 130,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Gold outer ring for luxury feel
        border: Border.all(
          color: const Color(0xFFFFD700), // Gold
          width: 3,
        ),
        // Slightly lighter teal background inside circle
        color: const Color(0xFF00695C),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 4,
            offset: const Offset(0, 8),
          ),
          // Gold glow effect
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.2),
            blurRadius: 30,
            spreadRadius: 8,
          ),
        ],
      ),
      child: const Center(
        // Book icon representing the bookstore
        child: Icon(
          Icons.menu_book_rounded,
          size: 65,
          color: Color(0xFFFFD700), // Gold icon
        ),
      ),
    );
  }

  // ── Widget: App Name + Tagline ────────────────────────────────────
  Widget _buildBrandingText() {
    return Column(
      children: [
        // Main app name "E-Kitaab"
        const Text(
          'E-Kitaab',
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w800,
            color: Color(0xFFFFD700), // Gold for the title
            letterSpacing: 2.5,
            shadows: [
              Shadow(
                color: Colors.black38,
                offset: Offset(2, 3),
                blurRadius: 6,
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Decorative divider line
        Container(
          width: 60,
          height: 2,
          decoration: BoxDecoration(
            color: Colors.white54,
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        const SizedBox(height: 10),

        // Tagline
        const Text(
          'AI-Powered Online Book Store',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white70,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w300,
          ),
        ),

        const SizedBox(height: 6),

        // Urdu/Sub tagline for cultural touch
        const Text(
          '📚  پڑھو، سیکھو، بڑھو',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white54,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // ── Widget: Loading dots / spinner at bottom ──────────────────────
  Widget _buildLoadingIndicator() {
    return Column(
      children: [
        // Small circular progress indicator with gold color
        const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(
              Color(0xFFFFD700), // Gold spinner
            ),
          ),
        ),

        const SizedBox(height: 12),

        // "Loading..." text
        const Text(
          'Loading...',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}


// ============================================================
// FILE: lib/main.dart
// DESCRIPTION: App entry point with GoRouter + ProviderScope setup
// NOTE: This is the main.dart shell. Other routes will be
//       added as we build each screen.
// ============================================================

/*
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'screens/splash_screen.dart';
// Import other screens as you build them:
// import 'screens/login_screen.dart';
// import 'screens/home_screen.dart';

void main() {
  runApp(
    // ProviderScope: Required wrapper for Riverpod state management
    const ProviderScope(
      child: EKitaabApp(),
    ),
  );
}

class EKitaabApp extends StatelessWidget {
  const EKitaabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'E-Kitaab',
      debugShowCheckedModeBanner: false,

      // App Theme: Dark Teal + Gold color palette
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF004D40),
          brightness: Brightness.dark,
        ),
        primaryColor: const Color(0xFF004D40),
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
        useMaterial3: true,
      ),

      // GoRouter configuration — MaterialApp.router is REQUIRED with GoRouter
      routerConfig: _router,
    );
  }
}

// GoRouter: Define all 7 app routes here
final GoRouter _router = GoRouter(
  initialLocation: '/', // Start at Splash Screen
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    // ← Add routes below as you build each screen:
    // GoRoute(path: '/login',   builder: (_, __) => const LoginScreen()),
    // GoRoute(path: '/home',    builder: (_, __) => const HomeScreen()),
    // GoRoute(path: '/book/:id',builder: (_, __) => const BookDetailScreen()),
    // GoRoute(path: '/ai',      builder: (_, __) => const AiHelperScreen()),
    // GoRoute(path: '/cart',    builder: (_, __) => const CartScreen()),
    // GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
  ],
);
*/