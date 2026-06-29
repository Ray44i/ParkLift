// ============================================================
// Settings Page
// ------------------------------------------------------------
// This page allows users to configure elevator simulation
// settings and operational behavior.
//
// Features:
// - Configure building floor count
// - Change elevator speed mode
// - Enable or disable sound effects
// - Reset the simulation system
//
// Technologies Used:
// - Flutter
// - Provider State Management
// - Interactive Settings Controls
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../state/elevator_provider.dart';

// Elevator simulation settings screen.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override

  // Builds the settings page user interface.
  Widget build(BuildContext context) {

    // Listen to elevator state changes.
    final elevator = context.watch<ElevatorProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,

      // Top application bar.
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: Colors.white,

        title: const Text(
          'Simulation Settings',
          style: TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),

          physics:
          const BouncingScrollPhysics(),

          child: Column(
            children: [

              // ============================================================
              // Building configuration section.
              // ============================================================

              _Card(
                icon: Icons.apartment_rounded,

                title: 'Building Configuration',

                subtitle:
                'Adjust the total number of elevator floors',

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    // Current maximum floors display.
                    Row(
                      children: [
                        Text(
                          '${elevator.maxFloors}',

                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight:
                            FontWeight.w900,
                            fontSize: 34,
                          ),
                        ),

                        const SizedBox(width: 6),

                        const Text(
                          'Floors',
                          style: TextStyle(
                            color:
                            AppColors
                                .textSecondary,
                            fontWeight:
                            FontWeight.w700,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Slider used to configure total building floors.
                    SliderTheme(
                      data: SliderTheme.of(context)
                          .copyWith(
                        activeTrackColor:
                        AppColors.primary,

                        inactiveTrackColor:
                        AppColors.border,

                        thumbColor:
                        AppColors.primary,

                        overlayColor:
                        AppColors.primary
                            .withOpacity(0.14),

                        trackHeight: 5,
                      ),

                      child: Slider(
                        value: elevator.maxFloors
                            .toDouble(),

                        min: AppConstants
                            .minFloors
                            .toDouble(),

                        max: AppConstants
                            .maxFloors
                            .toDouble(),

                        divisions:
                        AppConstants.maxFloors -
                            AppConstants
                                .minFloors,

                        onChanged:
                        elevator.updateMaxFloors,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ============================================================
              // Elevator movement speed section.
              // ============================================================

              _Card(
                icon: Icons.speed_rounded,

                title: 'Motion Simulation',

                subtitle:
                'Control elevator movement responsiveness',

                child: Row(
                  children: [

                    // Slow speed option.
                    Expanded(
                      child: _SpeedButton(
                        title: 'Slow',

                        subtitle: 'Smooth',

                        selected:
                        elevator.speedMode ==
                            'Slow',

                        onTap: () =>
                            elevator.updateSpeed(
                                'Slow'),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Normal speed option.
                    Expanded(
                      child: _SpeedButton(
                        title: 'Normal',

                        subtitle: 'Balanced',

                        selected:
                        elevator.speedMode ==
                            'Normal',

                        onTap: () =>
                            elevator.updateSpeed(
                                'Normal'),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Fast speed option.
                    Expanded(
                      child: _SpeedButton(
                        title: 'Fast',

                        subtitle: 'Rapid',

                        selected:
                        elevator.speedMode ==
                            'Fast',

                        onTap: () =>
                            elevator.updateSpeed(
                                'Fast'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ============================================================
              // Audio configuration section.
              // ============================================================

              _Card(
                icon: Icons.volume_up_rounded,

                title: 'Audio System',

                subtitle:
                'Enable operational sounds and alerts',

                // Toggle operational sound effects.
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,

                  activeThumbColor:
                  AppColors.primary,

                  activeTrackColor:
                  AppColors.primary
                      .withOpacity(0.4),

                  inactiveThumbColor:
                  Colors.white,

                  inactiveTrackColor:
                  AppColors.border
                      .withOpacity(0.7),

                  // Current audio state title.
                  title: Text(
                    elevator.soundEnabled
                        ? 'Audio Enabled'
                        : 'Audio Disabled',

                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight:
                      FontWeight.w800,
                    ),
                  ),

                  // Audio description.
                  subtitle: Text(
                    elevator.soundEnabled
                        ? 'Buttons, alerts, movement notifications, and emergency alarms are active'
                        : 'All elevator sounds are currently muted',

                    style: const TextStyle(
                      color:
                      AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),

                  value: elevator.soundEnabled,

                  onChanged:
                  elevator.toggleSound,
                ),
              ),

              const SizedBox(height: 18),

              // ============================================================
              // Reset system button.
              // ============================================================

              SizedBox(
                width: double.infinity,
                height: 62,

                child: ElevatedButton(

                  // Reset elevator simulation system.
                  onPressed:
                  elevator.resetSystem,

                  style:
                  ElevatedButton.styleFrom(
                    elevation: 0,

                    backgroundColor:
                    AppColors.emergency,

                    foregroundColor:
                    Colors.white,

                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                          22),
                    ),
                  ),

                  child: const Row(
                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [

                      // Reset icon.
                      Icon(
                        Icons.restart_alt_rounded,
                        size: 26,
                      ),

                      SizedBox(width: 12),

                      Column(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .center,

                        children: [

                          // Reset button title.
                          Text(
                            'Reset Simulation',
                            style: TextStyle(
                              fontWeight:
                              FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),

                          SizedBox(height: 2),

                          // Reset button subtitle.
                          Text(
                            'Restore elevator to default state',
                            style: TextStyle(
                              fontWeight:
                              FontWeight.w600,
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Reusable Settings Card Widget
// Used for grouping settings sections.
// ============================================================

class _Card extends StatelessWidget {
  final Widget child;
  final IconData icon;
  final String title;
  final String subtitle;

  const _Card({
    required this.child,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override

  // Builds reusable settings card.
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius:
        BorderRadius.circular(28),

        border: Border.all(
          color: AppColors.border,
        ),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary
                .withOpacity(0.06),

            blurRadius: 24,

            offset: const Offset(0, 10),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          // Card header section.
          Row(
            children: [

              // Section icon container.
              Container(
                width: 44,
                height: 44,

                decoration: BoxDecoration(
                  color: AppColors.primary
                      .withOpacity(0.10),

                  borderRadius:
                  BorderRadius.circular(15),

                  border: Border.all(
                    color: AppColors.primary
                        .withOpacity(0.32),
                  ),
                ),

                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              // Section title and subtitle.
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    // Card title.
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight:
                        FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),

                    const SizedBox(height: 3),

                    // Card subtitle.
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color:
                        AppColors
                            .textSecondary,
                        fontWeight:
                        FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Card content widget.
          child,
        ],
      ),
    );
  }
}

// ============================================================
// Speed Selection Button Widget
// Used for selecting elevator speed modes.
// ============================================================

class _SpeedButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _SpeedButton({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override

  // Builds elevator speed selection button.
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 250),

        height: 78,

        decoration: BoxDecoration(

          // Selected button gradient effect.
          gradient:
          selected
              ? AppColors.mainGradient
              : null,

          color:
          selected
              ? null
              : AppColors.background2,

          borderRadius:
          BorderRadius.circular(20),

          border: Border.all(
            color:
            selected
                ? AppColors.primary
                : AppColors.border,
          ),

          // Glow effect for selected button.
          boxShadow:
          selected
              ? [
            BoxShadow(
              color: AppColors.primary
                  .withOpacity(0.28),

              blurRadius: 22,

              offset:
              const Offset(0, 8),
            ),
          ]
              : [],
        ),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            // Speed title.
            Text(
              title,
              style: TextStyle(
                color:
                selected
                    ? Colors.black
                    : Colors.white,

                fontWeight:
                FontWeight.w900,

                fontSize: 15,
              ),
            ),

            const SizedBox(height: 4),

            // Speed subtitle.
            Text(
              subtitle,
              style: TextStyle(
                color:
                selected
                    ? Colors.black87
                    : AppColors.textSecondary,

                fontWeight:
                FontWeight.w600,

                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}