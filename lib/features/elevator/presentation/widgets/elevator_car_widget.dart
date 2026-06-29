// ============================================================
// Elevator Car Widget
// ------------------------------------------------------------
// This widget visually represents the elevator cabin inside
// the ParkLift Smart Parking Elevator System.
//
// Features:
// - Animated elevator movement
// - Door opening and closing animation
// - Emergency visual effects
// - Elevator shaft visualization
// - Dynamic floor alignment
//
// Technologies Used:
// - Flutter Animations
// - AnimatedContainer
// - AnimatedAlign
// - Custom UI Components
// ============================================================

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../state/elevator_state.dart';

// Main elevator cabin visualization widget.
class ElevatorCarWidget extends StatefulWidget {
  // Current elevator floor position.
  final int currentFloor;

  // Maximum number of building floors.
  final int maxFloors;

  // Current elevator operational state.
  final ElevatorStatus status;

  const ElevatorCarWidget({
    super.key,
    required this.currentFloor,
    required this.maxFloors,
    required this.status,
  });

  @override
  State<ElevatorCarWidget> createState() =>
      _ElevatorCarWidgetState();
}

class _ElevatorCarWidgetState
    extends State<ElevatorCarWidget>
    with SingleTickerProviderStateMixin {

  // Controls emergency pulse animation.
  late final AnimationController _pulseController;

  // Pulse glow animation.
  late final Animation<double> _pulse;

  // Check if emergency lockdown is active.
  bool get _isEmergency =>
      widget.status ==
          ElevatorStatus.emergencyLockdown;

  // Check if elevator doors are currently open.
  bool get _doorOpen =>
      widget.status ==
          ElevatorStatus.doorOpening;

  // Check if elevator is currently moving.
  bool get _isMoving =>
      widget.status ==
          ElevatorStatus.movingUp ||
          widget.status ==
              ElevatorStatus.movingDown;

  @override

  // Initialize elevator animations.
  void initState() {
    super.initState();

    // Emergency pulse animation controller.
    _pulseController = AnimationController(
      vsync: this,
      duration:
      const Duration(milliseconds: 760),
    );

    // Pulse animation configuration.
    _pulse = Tween<double>(
      begin: 0.25,
      end: 0.75,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // Start repeating pulse animation.
    _pulseController.repeat(reverse: true);
  }

  @override

  // Dispose animation controller to prevent memory leaks.
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override

  // Builds the elevator cabin interface.
  Widget build(BuildContext context) {

    // Calculate elevator vertical alignment.
    final alignmentY = _calculateAlignment();

    return LayoutBuilder(
      builder: (context, constraints) {

        // Shaft container height.
        final shaftHeight =
            constraints.maxHeight;

        // Dynamic elevator car height.
        final carHeight =
        shaftHeight < 360 ? 68.0 : 76.0;

        // Dynamic elevator car width.
        final carWidth =
        constraints.maxWidth < 86
            ? 64.0
            : 72.0;

        return AnimatedBuilder(
          animation: _pulse,

          builder: (context, _) {
            return Stack(
              children: [

                // ========================================================
                // Elevator shaft background.
                // ========================================================

                Positioned.fill(
                  child: _ShaftBackground(
                    maxFloors:
                    widget.maxFloors,

                    emergency:
                    _isEmergency,

                    pulse:
                    _pulse.value,

                    moving:
                    _isMoving,
                  ),
                ),

                // ========================================================
                // Animated elevator cabin.
                // ========================================================

                AnimatedAlign(
                  duration:
                  const Duration(
                      milliseconds: 950),

                  curve:
                  Curves.easeInOutCubicEmphasized,

                  alignment:
                  Alignment(0, alignmentY),

                  child: AnimatedContainer(
                    duration:
                    const Duration(
                        milliseconds: 300),

                    height: carHeight,
                    width: carWidth,

                    decoration: BoxDecoration(

                      // Emergency gradient styling.
                      gradient: _isEmergency
                          ? const LinearGradient(
                        begin:
                        Alignment
                            .topLeft,

                        end: Alignment
                            .bottomRight,

                        colors: [
                          AppColors
                              .emergency,
                          Color(0xFF8B1E1E),
                        ],
                      )

                      // Default elevator gradient.
                          : AppColors
                          .mainGradient,

                      borderRadius:
                      BorderRadius.circular(
                          22),

                      // Elevator glow effects.
                      boxShadow: [
                        BoxShadow(
                          color: _isEmergency
                              ? AppColors
                              .emergency
                              .withOpacity(
                              _pulse
                                  .value)

                              : AppColors
                              .primary
                              .withOpacity(
                            _isMoving
                                ? 0.62
                                : 0.34,
                          ),

                          blurRadius:
                          _isMoving ||
                              _isEmergency
                              ? 38
                              : 24,

                          spreadRadius:
                          _isMoving ||
                              _isEmergency
                              ? 4
                              : 1,
                        ),
                      ],
                    ),

                    child: ClipRRect(
                      borderRadius:
                      BorderRadius.circular(
                          22),

                      child: Stack(
                        alignment: Alignment.center,

                        children: [

                          // =================================================
                          // Moving elevator light reflection effect.
                          // =================================================

                          if (_isMoving &&
                              !_isEmergency)

                            Positioned.fill(
                              child: DecoratedBox(
                                decoration:
                                BoxDecoration(
                                  gradient:
                                  LinearGradient(
                                    begin:
                                    Alignment
                                        .topCenter,

                                    end: Alignment
                                        .bottomCenter,

                                    colors: [
                                      Colors.white
                                          .withOpacity(
                                          0.16),

                                      Colors
                                          .transparent,

                                      Colors.black
                                          .withOpacity(
                                          0.14),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                          // =================================================
                          // Elevator icon.
                          // =================================================

                          Icon(
                            _isEmergency
                                ? Icons
                                .warning_rounded
                                : Icons
                                .elevator_rounded,

                            size: 32,
                            color: Colors.black,
                          ),

                          // =================================================
                          // Left elevator door animation.
                          // =================================================

                          AnimatedPositioned(
                            duration:
                            const Duration(
                                milliseconds:
                                520),

                            curve: Curves
                                .easeInOutCubic,

                            left: _doorOpen
                                ? -carWidth / 2
                                : 0,

                            top: 0,
                            bottom: 0,

                            width: carWidth / 2,

                            child: Container(
                              margin:
                              const EdgeInsets
                                  .symmetric(
                                vertical: 9,
                              ),

                              decoration:
                              BoxDecoration(
                                color: Colors.black
                                    .withOpacity(
                                    0.24),

                                borderRadius:
                                const BorderRadius
                                    .horizontal(
                                  left:
                                  Radius.circular(
                                      16),
                                ),
                              ),
                            ),
                          ),

                          // =================================================
                          // Right elevator door animation.
                          // =================================================

                          AnimatedPositioned(
                            duration:
                            const Duration(
                                milliseconds:
                                520),

                            curve: Curves
                                .easeInOutCubic,

                            right: _doorOpen
                                ? -carWidth / 2
                                : 0,

                            top: 0,
                            bottom: 0,

                            width: carWidth / 2,

                            child: Container(
                              margin:
                              const EdgeInsets
                                  .symmetric(
                                vertical: 9,
                              ),

                              decoration:
                              BoxDecoration(
                                color: Colors.black
                                    .withOpacity(
                                    0.24),

                                borderRadius:
                                const BorderRadius
                                    .horizontal(
                                  right:
                                  Radius.circular(
                                      16),
                                ),
                              ),
                            ),
                          ),

                          // =================================================
                          // Door open indicator label.
                          // =================================================

                          if (_doorOpen)

                            const Positioned(
                              bottom: 7,

                              child: Text(
                                'OPEN',

                                style: TextStyle(
                                  color:
                                  Colors.black,

                                  fontSize: 8,

                                  fontWeight:
                                  FontWeight
                                      .w900,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Calculates vertical alignment for elevator movement.
  double _calculateAlignment() {

    if (widget.maxFloors <= 1) return 1;

    final percentage =
        (widget.currentFloor - 1) /
            (widget.maxFloors - 1);

    return 1 - (percentage * 2);
  }
}

// ============================================================
// Elevator Shaft Background Widget
// Displays building floors and shaft visuals.
// ============================================================

class _ShaftBackground extends StatelessWidget {
  final int maxFloors;
  final bool emergency;
  final double pulse;
  final bool moving;

  const _ShaftBackground({
    required this.maxFloors,
    required this.emergency,
    required this.pulse,
    required this.moving,
  });

  @override

  // Builds elevator shaft background.
  Widget build(BuildContext context) {

    // Dynamic shaft glow color.
    final glowColor =
    emergency
        ? AppColors.emergency
        : AppColors.primary;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,

        borderRadius:
        BorderRadius.circular(24),

        border: Border.all(
          color: emergency
              ? AppColors.emergency
              .withOpacity(pulse)
              : AppColors.border,

          width: emergency ? 1.8 : 1,
        ),

        // Shaft glow effects.
        boxShadow: [

          // Emergency glow effect.
          if (emergency)
            BoxShadow(
              color: AppColors.emergency
                  .withOpacity(
                  pulse * 0.55),

              blurRadius: 30,
              spreadRadius: 2,
            ),

          // Moving glow effect.
          if (moving && !emergency)
            BoxShadow(
              color: AppColors.primary
                  .withOpacity(0.18),

              blurRadius: 26,
              spreadRadius: 1,
            ),
        ],
      ),

      child: Stack(
        children: [

          // ============================================================
          // Vertical shaft light effect.
          // ============================================================

          Positioned.fill(
            child: Container(
              margin:
              const EdgeInsets.symmetric(
                  horizontal: 26),

              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin:
                  Alignment.topCenter,

                  end:
                  Alignment.bottomCenter,

                  colors: [
                    Colors.transparent,

                    glowColor.withOpacity(
                      moving || emergency
                          ? 0.16
                          : 0.05,
                    ),

                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ============================================================
          // Building floor markers.
          // ============================================================

          Positioned.fill(
            child: Column(
              mainAxisAlignment:
              MainAxisAlignment
                  .spaceEvenly,

              children: List.generate(
                maxFloors,

                    (index) {

                  // Current displayed floor number.
                  final floorNumber =
                      maxFloors - index;

                  return Row(
                    children: [

                      // Left shaft marker.
                      Container(
                        width: 10,
                        height: 1.2,

                        margin:
                        const EdgeInsets.only(
                            left: 8),

                        color: AppColors.border
                            .withOpacity(0.85),
                      ),

                      const Spacer(),

                      // Floor number label.
                      Text(
                        '$floorNumber',

                        style: TextStyle(
                          color: AppColors
                              .textSecondary
                              .withOpacity(0.35),

                          fontSize: 9,

                          fontWeight:
                          FontWeight.w800,
                        ),
                      ),

                      const Spacer(),

                      // Right shaft marker.
                      Container(
                        width: 10,
                        height: 1.2,

                        margin:
                        const EdgeInsets.only(
                            right: 8),

                        color: AppColors.border
                            .withOpacity(0.85),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}