// ============================================================
// FILE: lib/main.dart
// PROJECT: E-Kitaab – AI-Powered Online Book Store
// ============================================================
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Screen imports
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/book_detail_screen.dart'; // Sahi file name (Case sensitive)

void main() {
  runApp(
    const ProviderScope(
      child: EKitaabApp(),
    ),
  );
}

// --- Custom Scroll Behavior (Taake mouse se boxes move hon) ---
class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}

class EKitaabApp extends StatelessWidget {
  const EKitaabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'E-Kitaab',
      debugShowCheckedModeBanner: false,
      scrollBehavior: MyCustomScrollBehavior(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF004D40),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1A1A2E),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

// ── GoRouter Config ──────────────────────────────────────────
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    // 1. Splash Screen
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),

    // 2. Login Screen
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),

    // 3. HomeScreen
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),

    // 4. Book Details (FIXED: Ab yeh route register ho gaya hai)
    GoRoute(
      path: '/book/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return BookDetailScreen(bookId: id);
      },
    ),
  ],
);