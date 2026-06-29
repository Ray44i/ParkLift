
// Emergency Button Widget

// This widget provides emergency safety controls for the
// ParkLift Smart Parking Elevator System.
//
// Features:
// - Emergency lockdown activation
// - System restart functionality
// - Emergency visual indicators
// - Safety control panel
//
// Technologies Used:
// - Flutter Widgets
// - Provider State Management
// - Interactive Safety Controls


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../state/elevator_provider.dart';

// Main emergency control panel widget.
class EmergencyButtonWidget extends StatelessWidget {
  const EmergencyButtonWidget({super.key});

  @override

  // Builds emergency control panel interface.
  Widget build(BuildContext context) {

    // Listen to elevator state changes.
    final elevator = context.watch<ElevatorProvider>();

    // Check whether emergency mode is active.
    final bool emergency =
        elevator.emergencyMode;

    return Padding(
      padding:
      const EdgeInsets.symmetric(
          horizontal: 16),

      child: Container(
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: AppColors.surface,

          borderRadius:
          BorderRadius.circular(26),

          border: Border.all(

            // Dynamic border color based on emergency state.
            color: emergency
                ? AppColors.emergency
                : AppColors.border,
          ),

          // Emergency glow effect.
          boxShadow: [
            BoxShadow(
              color: emergency
                  ? AppColors.emergency
                  .withOpacity(0.16)
                  : Colors.black
                  .withOpacity(0.08),

              blurRadius: 24,

              offset: const Offset(0, 10),
            ),
          ],
        ),

        child: Row(
          children: [

            // ============================================================
            // Emergency lockdown activation button.
            // ============================================================

            Expanded(
              child: SizedBox(
                height: 62,

                child: ElevatedButton(

                  // Disable emergency button when already active.
                  onPressed: emergency
                      ? null
                      : elevator.emergencyStop,

                  style:
                  ElevatedButton.styleFrom(
                    elevation: 0,

                    backgroundColor:
                    AppColors.emergency,

                    foregroundColor:
                    Colors.white,

                    disabledBackgroundColor:
                    AppColors.emergency
                        .withOpacity(0.42),

                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(
                          22),
                    ),

                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                  ),

                  child: Row(
                    children: [

                      // Emergency warning icon container.
                      Container(
                        width: 42,
                        height: 42,

                        decoration: BoxDecoration(
                          color: Colors.white
                              .withOpacity(0.12),

                          shape: BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons.warning_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),

                      const SizedBox(width: 14),

                      // Emergency button text section.
                      const Expanded(
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .center,

                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            // Emergency title.
                            Text(
                              'Emergency Lockdown',

                              style: TextStyle(
                                fontWeight:
                                FontWeight
                                    .w900,

                                fontSize: 15,
                              ),
                            ),

                            SizedBox(height: 2),

                            // Emergency description.
                            Text(
                              'Immediately stop elevator activity',

                              style: TextStyle(
                                fontWeight:
                                FontWeight
                                    .w600,

                                fontSize: 11,

                                color:
                                Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Lock icon when emergency mode inactive.
                      if (!emergency)

                        const Icon(
                          Icons
                              .lock_outline_rounded,

                          color: Colors.white,
                          size: 22,
                        ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // ============================================================
            // System restart button.
            // ============================================================

            SizedBox(
              width: 74,
              height: 62,

              child: OutlinedButton(

                // Reset entire elevator system.
                onPressed:
                elevator.resetSystem,

                style:
                OutlinedButton.styleFrom(

                  // Dynamic foreground color.
                  foregroundColor: emergency
                      ? AppColors.emergency
                      : AppColors.primary,

                  // Dynamic border styling.
                  side: BorderSide(
                    color: emergency
                        ? AppColors.emergency
                        : AppColors.primary,

                    width: 1.3,
                  ),

                  // Dynamic background styling.
                  backgroundColor: emergency
                      ? AppColors.emergency
                      .withOpacity(0.06)
                      : AppColors.primary
                      .withOpacity(0.04),

                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                        22),
                  ),
                ),

                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,

                  children: [

                    // Restart icon.
                    Icon(
                      Icons.restart_alt_rounded,

                      size: 24,

                      color: emergency
                          ? AppColors.emergency
                          : AppColors.primary,
                    ),

                    const SizedBox(height: 3),

                    // Restart button label.
                    Text(
                      emergency
                          ? 'RESET'
                          : 'RESTART',

                      style: TextStyle(
                        fontSize: 9,

                        fontWeight:
                        FontWeight.w900,

                        color: emergency
                            ? AppColors.emergency
                            : AppColors.primary,

                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}