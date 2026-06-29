// ============================================================
// Splash Page
// ------------------------------------------------------------
// This page is the first screen shown when the application opens.
//
// Features:
// - Displays ParkLift branding
// - Shows smooth fade and scale animations
// - Displays a loading indicator
// - Automatically navigates to the login page
//
// Technologies Used:
// - Flutter
// - AnimationController
// - Timer Navigation
// ============================================================

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';

// Main splash screen of the application.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  // Controls the splash screen animations.
  late final AnimationController _controller;

  // Fade animation for smooth screen appearance.
  late final Animation<double> _fade;

  // Scale animation for the logo entrance effect.
  late final Animation<double> _scale;

  @override
  // Initialize animations and automatic navigation.
  void initState() {
    super.initState();

    // Animation controller for splash transition effects.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    // Fade animation configuration.
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    // Scale animation configuration.
    _scale = Tween<double>(begin: 0.82, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    // Start splash animations.
    _controller.forward();

    // Navigate to login page after splash delay.
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    });
  }

  @override
  // Dispose animation controller to prevent memory leaks.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  // Builds the splash screen user interface.
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Application logo container.
                Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    gradient: AppColors.mainGradient,
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.45),
                        blurRadius: 42,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.elevator_rounded,
                    size: 58,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 28),

                // Application name.
                const Text(
                  'ParkLift',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),

                const SizedBox(height: 8),

                // Application subtitle.
                const Text(
                  'Smart Parking Elevator System',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 34),

                // Loading indicator.
                SizedBox(
                  width: 160,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      backgroundColor: AppColors.surfaceSoft,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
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