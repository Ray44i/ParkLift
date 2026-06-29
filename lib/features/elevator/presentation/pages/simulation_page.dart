// ============================================================
// Elevator Simulation Page
// ------------------------------------------------------------
// This page simulates the full Smart Parking Elevator System.
//
// Features:
// - Real-time elevator movement
// - Multi-floor requests
// - Queue management
// - Emergency lockdown system
// - Elevator animation and controls
//
// Technologies Used:
// - Flutter
// - Provider State Management
// - Custom Elevator Widgets
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../state/elevator_provider.dart';
import '../widgets/control_panel_widget.dart';
import '../widgets/elevator_car_widget.dart';
import '../widgets/emergency_button_widget.dart';
import '../widgets/floor_widget.dart';
import '../widgets/queue_viewer_widget.dart';
import 'settings_page.dart';

// Main elevator simulation screen.
class SimulationPage extends StatelessWidget {
  const SimulationPage({super.key});

  @override

  // Builds the elevator simulation interface.
  Widget build(BuildContext context) {

    // Listen to elevator state changes.
    final elevator = context.watch<ElevatorProvider>();

    // Check whether emergency mode is active.
    final bool isEmergency = elevator.emergencyMode;

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),

          child: Column(
            children: [

              // ============================================================
              // Top navigation bar section.
              // ============================================================

              Padding(
                padding:
                const EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    10),

                child: Row(
                  children: [

                    // Back navigation button.
                    IconButton(
                      onPressed: () =>
                          Navigator.pop(context),

                      icon: const Icon(
                        Icons
                            .arrow_back_ios_new_rounded,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Page title.
                    const Expanded(
                      child: Text(
                        'Elevator Simulation',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight:
                          FontWeight.w900,
                        ),
                      ),
                    ),

                    // Navigate to debug monitor page.
                    IconButton(
                      tooltip: 'Debug Monitor',

                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.debug,
                        );
                      },

                      icon: const Icon(
                        Icons.bug_report_rounded,
                        color: Colors.white,
                      ),
                    ),

                    // Navigate to settings page.
                    IconButton(
                      tooltip:
                      'Simulation Settings',

                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const SettingsPage(),
                          ),
                        );
                      },

                      icon: const Icon(
                        Icons.settings_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // ============================================================
              // Emergency lockdown warning section.
              // ============================================================

              if (isEmergency)

              // Emergency warning container.
                Container(
                  margin:
                  const EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      14),

                  padding:
                  const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: AppColors.emergency
                        .withValues(alpha: 0.18),

                    borderRadius:
                    BorderRadius.circular(
                        24),

                    border: Border.all(
                      color:
                      AppColors.emergency,
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: AppColors
                            .emergency
                            .withValues(
                            alpha: 0.25),

                        blurRadius: 24,
                      ),
                    ],
                  ),

                  child: const Row(
                    children: [

                      // Emergency icon.
                      Icon(
                        Icons.lock_rounded,
                        color:
                        AppColors.emergency,
                        size: 34,
                      ),

                      SizedBox(width: 16),

                      // Emergency warning text.
                      Expanded(
                        child: Text(
                          'EMERGENCY LOCKDOWN — elevator requests are disabled until the system is reset.',

                          style: TextStyle(
                            color: Colors.white,
                            fontWeight:
                            FontWeight.w800,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // ============================================================
              // Elevator shaft and floors section.
              // ============================================================

              SizedBox(

                // Dynamic simulation height depending on floor count.
                height:
                elevator.maxFloors <= 6
                    ? 560
                    : elevator.maxFloors <= 8
                    ? 680
                    : 820,

                child: Container(
                  margin:
                  const EdgeInsets.symmetric(
                      horizontal: 16),

                  padding:
                  const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: AppColors.surface,

                    borderRadius:
                    BorderRadius.circular(
                        28),

                    border: Border.all(
                      color: isEmergency
                          ? AppColors.emergency
                          : AppColors.border,
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: isEmergency
                            ? AppColors
                            .emergency
                            .withValues(
                            alpha: 0.18)
                            : AppColors
                            .primary
                            .withValues(
                            alpha: 0.06),

                        blurRadius: 30,
                      ),
                    ],
                  ),

                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                    children: [

                      // ====================================================
                      // Building floors section.
                      // ====================================================

                      Expanded(
                        child:
                        SingleChildScrollView(
                          physics:
                          const BouncingScrollPhysics(),

                          child: Column(

                            // Generate building floors dynamically.
                            children: List.generate(
                              elevator.maxFloors,

                                  (index) {

                                // Calculate actual floor number.
                                final floor =
                                    elevator
                                        .maxFloors -
                                        index;

                                // Create floor widget.
                                return FloorWidget(
                                  floor: floor,
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 14),

                      // ====================================================
                      // Elevator car visualization section.
                      // ====================================================

                      SizedBox(
                        width: 110,

                        child: ElevatorCarWidget(
                          currentFloor:
                          elevator
                              .currentFloor,

                          maxFloors:
                          elevator.maxFloors,

                          status:
                          elevator.status,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ============================================================
              // Queue monitoring and statistics section.
              // ============================================================

              QueueViewerWidget(
                queue: elevator.queue,

                currentFloor:
                elevator.currentFloor,

                direction:
                elevator.directionSymbol,

                status:
                elevator.statusText,

                totalRequests:
                elevator.totalRequests,

                completedRequests:
                elevator.completedRequests,

                visitedFloors:
                elevator
                    .visitedFloors
                    .length,

                emergencyCount:
                elevator.emergencyCount,
              ),

              const SizedBox(height: 14),

              // ============================================================
              // Elevator control panel section.
              // ============================================================

              const ControlPanelWidget(),

              const SizedBox(height: 10),

              // ============================================================
              // Emergency controls section.
              // ============================================================

              const EmergencyButtonWidget(),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}