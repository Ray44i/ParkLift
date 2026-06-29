// ============================================================
// Floor Widget
// ------------------------------------------------------------
// This widget represents a single building floor inside the
// ParkLift Smart Parking Elevator System.
//
// Features:
// - Displays floor information
// - Handles elevator call requests
// - Shows current elevator position
// - Displays queued requests
// - Supports emergency lockdown mode
//
// Technologies Used:
// - Flutter Widgets
// - Provider State Management
// - Animated UI Components
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../state/elevator_provider.dart';

// Main floor display widget.
class FloorWidget extends StatelessWidget {

  // Current floor number.
  final int floor;

  const FloorWidget({
    super.key,
    required this.floor,
  });

  @override

  // Builds individual floor interface.
  Widget build(BuildContext context) {

    // Listen to elevator state changes.
    final elevator = context.watch<ElevatorProvider>();

    // Check if elevator is currently on this floor.
    final bool isCurrent =
        elevator.currentFloor == floor;

    // Check if this floor is already queued.
    final bool isQueued =
    elevator.queue.contains(floor);

    // Check if emergency lockdown is active.
    final bool disabled =
        elevator.emergencyMode;

    // Detect lobby floor.
    final bool isLobby = floor == 1;

    // Detect top floor.
    final bool isTopFloor =
        floor == elevator.maxFloors;

    // Check if upward movement is allowed.
    final bool canGoUp = !isTopFloor;

    // Check if downward movement is allowed.
    final bool canGoDown = !isLobby;

    return AnimatedContainer(
      duration:
      const Duration(milliseconds: 320),

      curve: Curves.easeInOutCubic,

      margin:
      const EdgeInsets.symmetric(
          vertical: 5),

      padding:
      const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ),

      decoration: BoxDecoration(

        // Dynamic floor background styling.
        color: disabled
            ? AppColors.emergency
            .withOpacity(0.06)
            : isCurrent
            ? AppColors.primary
            .withOpacity(0.14)
            : isQueued
            ? AppColors.secondary
            .withOpacity(0.08)
            : AppColors.background2,

        borderRadius:
        BorderRadius.circular(20),

        // Dynamic floor border styling.
        border: Border.all(
          color: disabled
              ? AppColors.emergency
              .withOpacity(0.45)
              : isCurrent
              ? AppColors.primary
              : isQueued
              ? AppColors.secondary
              : AppColors.border,

          width:
          isCurrent || isQueued
              ? 1.35
              : 1,
        ),

        // Glow effects for active floors.
        boxShadow: [

          // Current floor glow effect.
          if (isCurrent && !disabled)
            BoxShadow(
              color: AppColors.primary
                  .withOpacity(0.22),

              blurRadius: 18,

              offset: const Offset(0, 8),
            ),

          // Queued floor glow effect.
          if (isQueued &&
              !isCurrent &&
              !disabled)
            BoxShadow(
              color: AppColors.secondary
                  .withOpacity(0.12),

              blurRadius: 16,

              offset: const Offset(0, 6),
            ),
        ],
      ),

      child: Row(
        children: [

          // ============================================================
          // Floor icon section.
          // ============================================================

          _FloorIcon(
            isLobby: isLobby,
            isCurrent: isCurrent,
            disabled: disabled,
          ),

          const SizedBox(width: 10),

          // ============================================================
          // Floor information section.
          // ============================================================

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // Floor title text.
                Text(
                  isLobby
                      ? 'Lobby'
                      : 'Floor $floor',

                  maxLines: 1,

                  overflow:
                  TextOverflow.ellipsis,

                  style: TextStyle(
                    color: disabled
                        ? AppColors
                        .textSecondary
                        : isCurrent
                        ? AppColors.primary
                        : Colors.white,

                    fontWeight:
                    FontWeight.w900,

                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 3),

                Row(
                  children: [

                    // Floor description text.
                    Flexible(
                      child: Text(
                        isLobby
                            ? 'Ground access'
                            : 'Parking level',

                        maxLines: 1,

                        overflow:
                        TextOverflow
                            .ellipsis,

                        style: TextStyle(
                          color: AppColors
                              .textSecondary
                              .withOpacity(0.82),

                          fontWeight:
                          FontWeight.w600,

                          fontSize: 11,
                        ),
                      ),
                    ),

                    // Current or queued floor badge.
                    if ((isCurrent ||
                        isQueued) &&
                        !disabled) ...[
                      const SizedBox(width: 6),

                      _SmallBadge(
                        text: isCurrent
                            ? 'HERE'
                            : 'QUEUED',

                        color: isCurrent
                            ? AppColors.primary
                            : AppColors.secondary,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 6),

          // ============================================================
          // Elevator call buttons section.
          // ============================================================

          // Upward call button.
          if (canGoUp)
            _CallButton(
              icon:
              Icons.keyboard_arrow_up_rounded,

              disabled: disabled,

              onTap: () =>
                  elevator.addRequest(floor),
            ),

          // Downward call button.
          if (canGoDown)
            _CallButton(
              icon:
              Icons
                  .keyboard_arrow_down_rounded,

              disabled: disabled,

              onTap: () =>
                  elevator.addRequest(floor),
            ),
        ],
      ),
    );
  }
}

// ============================================================
// Floor Icon Widget
// Displays floor category icon.
// ============================================================

class _FloorIcon extends StatelessWidget {
  final bool isLobby;
  final bool isCurrent;
  final bool disabled;

  const _FloorIcon({
    required this.isLobby,
    required this.isCurrent,
    required this.disabled,
  });

  @override

  // Builds floor icon interface.
  Widget build(BuildContext context) {

    // Dynamic icon color.
    final Color color = disabled
        ? AppColors.textSecondary
        : isCurrent
        ? AppColors.primary
        : AppColors.secondary;

    return Container(
      width: 42,
      height: 42,

      decoration: BoxDecoration(
        color:
        color.withOpacity(
            disabled ? 0.06 : 0.12),

        borderRadius:
        BorderRadius.circular(15),

        border: Border.all(
          color:
          color.withOpacity(
              disabled ? 0.18 : 0.35),
        ),
      ),

      child: Icon(

        // Dynamic floor icon.
        isLobby
            ? Icons.home_work_rounded
            : Icons.local_parking_rounded,

        color: color,
        size: 21,
      ),
    );
  }
}

// ============================================================
// Small Badge Widget
// Displays floor state indicators.
// ============================================================

class _SmallBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _SmallBadge({
    required this.text,
    required this.color,
  });

  @override

  // Builds floor state badge.
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 3,
      ),

      decoration: BoxDecoration(
        color: color.withOpacity(0.12),

        borderRadius:
        BorderRadius.circular(999),

        border: Border.all(
          color: color.withOpacity(0.35),
        ),
      ),

      child: Text(
        text,

        style: TextStyle(
          color: color,

          fontSize: 8,

          fontWeight:
          FontWeight.w900,

          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ============================================================
// Elevator Call Button Widget
// Handles floor request actions.
// ============================================================

class _CallButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool disabled;

  const _CallButton({
    required this.icon,
    required this.onTap,
    required this.disabled,
  });

  @override
  State<_CallButton> createState() =>
      _CallButtonState();
}

class _CallButtonState
    extends State<_CallButton> {

  // Controls press animation effect.
  bool _pressed = false;

  @override

  // Builds animated call button.
  Widget build(BuildContext context) {

    // Dynamic button color.
    final Color color =
    widget.disabled
        ? AppColors.emergency
        : AppColors.primary;

    return Padding(
      padding:
      const EdgeInsets.only(left: 6),

      child: GestureDetector(

        // Button press animations.
        onTapDown: widget.disabled
            ? null
            : (_) => setState(
              () => _pressed = true,
        ),

        onTapCancel: () => setState(
              () => _pressed = false,
        ),

        onTapUp: widget.disabled
            ? null
            : (_) => setState(
              () => _pressed = false,
        ),

        onTap:
        widget.disabled
            ? null
            : widget.onTap,

        child: AnimatedScale(
          duration:
          const Duration(milliseconds: 120),

          scale: _pressed ? 0.92 : 1,

          child: AnimatedContainer(
            duration:
            const Duration(milliseconds: 230),

            width: 38,
            height: 38,

            decoration: BoxDecoration(

              // Dynamic button background.
              color: widget.disabled
                  ? AppColors.emergency
                  .withOpacity(0.10)
                  : AppColors.surfaceSoft,

              borderRadius:
              BorderRadius.circular(14),

              border: Border.all(
                color:
                color.withOpacity(0.38),
              ),
            ),

            child: Icon(

              // Dynamic button icon.
              widget.disabled
                  ? Icons.lock_rounded
                  : widget.icon,

              color: color,
              size: 23,
            ),
          ),
        ),
      ),
    );
  }
}