// ============================================================
// Home Page
// ------------------------------------------------------------
// This page represents the main dashboard of the Smart Parking
// Elevator System.
//
// Features:
// - Displays live elevator information
// - Shows system statistics and current status
// - Allows navigation to simulation, settings, and history
// - Supports logout functionality
//
// Technologies Used:
// - Flutter
// - Provider State Management
// - Custom Animated UI Components
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';

import '../state/auth_provider.dart';
import '../state/elevator_provider.dart';

// Main dashboard page of the application.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {

  // Controls fade and slide entrance animations.
  late final AnimationController _controller;

  // Fade animation for smooth page appearance.
  late final Animation<double> _fade;

  // Slide animation for content transition.
  late final Animation<Offset> _slide;

  @override

  // Initialize page animations when the screen loads.
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _controller.forward();
  }

  @override

  // Dispose animation controller to prevent memory leaks.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override

  // Builds the main user interface of the home page.
  Widget build(BuildContext context) {

    // Listen to elevator state updates.
    final elevator = context.watch<ElevatorProvider>();

    // Listen to authentication state updates.
    final auth = context.watch<AuthProvider>();

    // Get current logged-in user name.
    final userName = auth.currentUser?.name ?? 'User';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Top welcome section.
                  _TopHeader(
                    userName: userName,
                    onLogout: () {

                      // Logout current user.
                      auth.logout();

                      // Navigate back to login screen.
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.login,
                            (route) => false,
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Main project branding section.
                  _HeroHeader(elevator: elevator),

                  const SizedBox(height: 22),

                  // System information card.
                  _SystemCard(elevator: elevator),

                  const SizedBox(height: 18),

                  // Statistics overview.
                  _StatsGrid(elevator: elevator),

                  const SizedBox(height: 24),

                  // Navigate to simulation screen.
                  _MainButton(
                    title: 'Start Simulation',
                    icon: Icons.play_arrow_rounded,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.simulation,
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Navigate to simulation history page.
                  _OutlineButton(
                    title: 'Simulation History',
                    icon: Icons.history_rounded,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.history,
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Navigate to settings page.
                  _OutlineButton(
                    title: 'Settings',
                    icon: Icons.tune_rounded,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.settings,
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Reset elevator system state.
                  _OutlineButton(
                    title: 'Reset System',
                    icon: Icons.restart_alt_rounded,
                    danger: false,
                    onTap: elevator.resetSystem,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Top Header Widget
// Displays welcome message and logout button.
// ============================================================

class _TopHeader extends StatelessWidget {
  final String userName;
  final VoidCallback onLogout;

  const _TopHeader({
    required this.userName,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back,',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
            ],
          ),
        ),

        // Logout button container.
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded),
            color: AppColors.primary,
            tooltip: 'Logout',
          ),
        ),
      ],
    );
  }
}

// ============================================================
// Hero Section
// Displays project branding and current system mode.
// ============================================================

class _HeroHeader extends StatelessWidget {
  final ElevatorProvider elevator;

  const _HeroHeader({required this.elevator});

  @override
  Widget build(BuildContext context) {

    // Check if emergency mode is active.
    final emergency = elevator.emergencyMode;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: emergency
              ? [
            AppColors.emergency.withOpacity(0.22),
            AppColors.surface,
          ]
              : [
            AppColors.primary.withOpacity(0.22),
            AppColors.secondary.withOpacity(0.10),
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: emergency
              ? AppColors.emergency
              : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: emergency
                ? AppColors.emergency.withOpacity(0.18)
                : AppColors.primary.withOpacity(0.16),
            blurRadius: 34,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [

              // Animated system icon.
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                height: 86,
                width: 86,
                decoration: BoxDecoration(
                  gradient: emergency
                      ? const LinearGradient(
                    colors: [
                      AppColors.emergency,
                      Color(0xFF8B1E1E),
                    ],
                  )
                      : AppColors.mainGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: emergency
                          ? AppColors.emergency.withOpacity(0.35)
                          : AppColors.primary.withOpacity(0.35),
                      blurRadius: 28,
                    ),
                  ],
                ),
                child: Icon(
                  emergency
                      ? Icons.warning_rounded
                      : Icons.local_parking_rounded,
                  size: 44,
                  color: Colors.black,
                ),
              ),

              const Spacer(),

              // Current system status badge.
              _StatusBadge(
                text: emergency ? 'LOCKDOWN' : 'ONLINE',
                danger: emergency,
              ),
            ],
          ),

          const SizedBox(height: 28),

          const Text(
            AppConstants.appName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              height: 1.05,
              letterSpacing: -1,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'A real-time Flutter simulation for a multi-floor parking elevator with queue logic, animated movement, safety lock, sound effects, and live monitoring.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              height: 1.55,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Small status badge used for ONLINE / LOCKDOWN states.
class _StatusBadge extends StatelessWidget {
  final String text;
  final bool danger;

  const _StatusBadge({
    required this.text,
    required this.danger,
  });

  @override
  Widget build(BuildContext context) {

    // Change badge color depending on system state.
    final color = danger
        ? AppColors.emergency
        : AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: color.withOpacity(0.7),
        ),
      ),
      child: Row(
        children: [
          Icon(
            danger
                ? Icons.lock_rounded
                : Icons.verified_rounded,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
// ============================================================
// System Information Card
// Shows current floor, max floors, and elevator status.
// ============================================================

class _SystemCard extends StatelessWidget {
  final ElevatorProvider elevator;

  const _SystemCard({required this.elevator});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),

        // Change border color during emergency state.
        border: Border.all(
          color: elevator.emergencyMode
              ? AppColors.emergency
              : AppColors.border,
        ),
      ),
      child: Column(
        children: [

          // Display maximum supported floors.
          _InfoRow(
            title: 'Max Floors',
            value: '${elevator.maxFloors}',
            icon: Icons.apartment_rounded,
          ),

          const SizedBox(height: 14),

          // Display current elevator floor.
          _InfoRow(
            title: 'Current Floor',
            value: '${elevator.currentFloor}',
            icon: Icons.layers_rounded,
          ),

          const SizedBox(height: 14),

          // Display current elevator status.
          _InfoRow(
            title: 'Status',
            value: elevator.statusText,
            icon: elevator.emergencyMode
                ? Icons.warning_rounded
                : Icons.monitor_heart_rounded,
            danger: elevator.emergencyMode,
          ),
        ],
      ),
    );
  }
}

// Displays elevator statistics in small dashboard cards.
class _StatsGrid extends StatelessWidget {
  final ElevatorProvider elevator;

  const _StatsGrid({required this.elevator});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [

        // Total requests received.
        _StatBox(
          label: 'Requests',
          value: '${elevator.totalRequests}',
          icon: Icons.format_list_numbered_rounded,
        ),

        const SizedBox(width: 10),

        // Successfully completed requests.
        _StatBox(
          label: 'Completed',
          value: '${elevator.completedRequests}',
          icon: Icons.check_circle_rounded,
        ),

        const SizedBox(width: 10),

        // Total visited floors.
        _StatBox(
          label: 'Visited',
          value: '${elevator.visitedFloors.length}',
          icon: Icons.route_rounded,
        ),
      ],
    );
  }
}

// Reusable statistics box widget.
class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatBox({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 108,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surface,
              AppColors.surface.withOpacity(0.82),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.05),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Icon container.
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 18,
              ),
            ),

            const Spacer(),

            // Statistic value.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                  height: 1,
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Statistic label.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  height: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Reusable information row used inside system cards.
class _InfoRow extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool danger;

  const _InfoRow({
    required this.title,
    required this.value,
    required this.icon,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {

    // Dynamic color depending on status type.
    final color = danger
        ? AppColors.emergency
        : AppColors.primary;

    return Row(
      children: [

        // Information icon container.
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),

        const SizedBox(width: 12),

        // Information title.
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),

        const Spacer(),

        // Information value.
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: danger
                  ? AppColors.emergency
                  : Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

// Primary action button used for important actions.
class _MainButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _MainButton({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(title),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.black,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}

// Secondary outlined button used for navigation actions.
class _OutlineButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  const _OutlineButton({
    required this.title,
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {

    // Change button color for dangerous actions.
    final color = danger
        ? AppColors.emergency
        : AppColors.primary;

    return SizedBox(
      height: 58,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(title),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}