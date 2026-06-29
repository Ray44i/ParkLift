// ============================================================
// Control Panel Widget
// ------------------------------------------------------------
// This widget represents the internal elevator control panel
// used inside the ParkLift Smart Parking Elevator System.
//
// Features:
// - Displays floor selection buttons
// - Shows current elevator floor
// - Displays queue information
// - Handles emergency lock state
// - Provides interactive elevator controls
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

// Main elevator control panel widget.
class ControlPanelWidget extends StatelessWidget {
  const ControlPanelWidget({super.key});

  @override

  // Builds the elevator control panel interface.
  Widget build(BuildContext context) {

    // Listen to elevator state changes.
    final elevator = context.watch<ElevatorProvider>();

    // Check if elevator is locked by emergency mode.
    final bool disabled = elevator.emergencyMode;

    // Check if elevator is currently moving.
    final bool isMoving = elevator.isMoving;

    return Container(
      margin:
      const EdgeInsets.symmetric(horizontal: 16),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius:
        BorderRadius.circular(28),

        border: Border.all(
          color: disabled
              ? AppColors.emergency
              : AppColors.border,
        ),

        boxShadow: [
          BoxShadow(
            color: disabled
                ? AppColors.emergency
                .withOpacity(0.16)
                : AppColors.primary
                .withOpacity(0.08),

            blurRadius: 26,

            offset: const Offset(0, 12),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          // ============================================================
          // Panel header section.
          // ============================================================

          _PanelHeader(
            disabled: disabled,
            isMoving: isMoving,
            currentFloor:
            elevator.currentFloor,
          ),

          const SizedBox(height: 18),

          // ============================================================
          // Dynamic floor buttons section.
          // ============================================================

          LayoutBuilder(
            builder: (context, constraints) {

              // Space between floor buttons.
              const double spacing = 10;

              // Dynamically calculate button size.
              final double buttonSize =
              ((constraints.maxWidth -
                  (spacing * 3)) /
                  4)
                  .clamp(54.0, 76.0);

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,

                // Generate floor buttons dynamically.
                children: List.generate(
                  elevator.maxFloors,

                      (index) {

                    // Current floor number.
                    final int floor = index + 1;

                    // Check whether floor is queued.
                    final bool selected =
                    elevator.queue.contains(
                        floor);

                    // Check whether floor is current floor.
                    final bool current =
                        elevator.currentFloor ==
                            floor;

                    return _FloorButton(
                      floor: floor,

                      size: buttonSize,

                      selected: selected,

                      current: current,

                      disabled: disabled,

                      // Add floor request on tap.
                      onTap: disabled
                          ? null
                          : () => elevator
                          .addRequest(floor),
                    );
                  },
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // ============================================================
          // Panel footer information section.
          // ============================================================

          _PanelFooter(
            disabled: disabled,

            queueCount:
            elevator.queue.length,

            status: elevator.statusText,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Panel Header Widget
// Displays elevator control panel status.
// ============================================================

class _PanelHeader extends StatelessWidget {
  final bool disabled;
  final bool isMoving;
  final int currentFloor;

  const _PanelHeader({
    required this.disabled,
    required this.isMoving,
    required this.currentFloor,
  });

  @override

  // Builds control panel header section.
  Widget build(BuildContext context) {

    // Dynamic color based on system state.
    final Color statusColor =
    disabled
        ? AppColors.emergency
        : AppColors.primary;

    return Row(
      children: [

        // Elevator status icon container.
        Container(
          width: 46,
          height: 46,

          decoration: BoxDecoration(
            color:
            statusColor.withOpacity(0.12),

            borderRadius:
            BorderRadius.circular(16),

            border: Border.all(
              color: statusColor
                  .withOpacity(0.38),
            ),
          ),

          child: Icon(

            // Dynamic icon depending on state.
            disabled
                ? Icons.lock_rounded
                : isMoving
                ? Icons
                .swap_vert_rounded
                : Icons
                .elevator_rounded,

            color: statusColor,
            size: 26,
          ),
        ),

        const SizedBox(width: 12),

        // Header title and subtitle.
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              // Panel title.
              const Text(
                'Inside Elevator Panel',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight:
                  FontWeight.w900,
                  fontSize: 18,
                  letterSpacing: -0.2,
                ),
              ),

              const SizedBox(height: 4),

              // Panel description.
              Text(
                disabled
                    ? 'Controls disabled during emergency lockdown'
                    : 'Select a floor from the elevator cabin',

                style: const TextStyle(
                  color:
                  AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        // Current floor / lock badge.
        Container(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 9,
          ),

          decoration: BoxDecoration(
            color:
            statusColor.withOpacity(0.10),

            borderRadius:
            BorderRadius.circular(999),

            border: Border.all(
              color:
              statusColor.withOpacity(
                  0.35),
            ),
          ),

          child: Text(
            disabled
                ? 'LOCKED'
                : 'F$currentFloor',

            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight:
              FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// Floor Button Widget
// Represents a selectable elevator floor.
// ============================================================

class _FloorButton extends StatefulWidget {
  final int floor;
  final double size;
  final bool selected;
  final bool current;
  final bool disabled;
  final VoidCallback? onTap;

  const _FloorButton({
    required this.floor,
    required this.size,
    required this.selected,
    required this.current,
    required this.disabled,
    required this.onTap,
  });

  @override
  State<_FloorButton> createState() =>
      _FloorButtonState();
}

class _FloorButtonState
    extends State<_FloorButton> {

  // Controls button press animation.
  bool _pressed = false;

  @override

  // Builds animated floor button widget.
  Widget build(BuildContext context) {

    // Dynamic active color based on state.
    final Color activeColor =
    widget.disabled
        ? AppColors.emergency
        : AppColors.primary;

    // Determine whether button is highlighted.
    final bool highlighted =
        widget.current ||
            widget.selected ||
            widget.disabled;

    return GestureDetector(

      // Press animation handlers.
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(
            () => _pressed = true,
      ),

      onTapCancel: () => setState(
            () => _pressed = false,
      ),

      onTapUp: widget.onTap == null
          ? null
          : (_) => setState(
            () => _pressed = false,
      ),

      onTap: widget.onTap,

      child: AnimatedScale(
        duration:
        const Duration(milliseconds: 120),

        scale: _pressed ? 0.94 : 1,

        child: AnimatedContainer(
          duration:
          const Duration(milliseconds: 260),

          width: widget.size,
          height: widget.size,

          alignment: Alignment.center,

          decoration: BoxDecoration(

            // Highlight current floor.
            gradient: widget.current &&
                !widget.disabled
                ? AppColors.mainGradient
                : null,

            color: widget.disabled
                ? AppColors.emergency
                .withOpacity(0.08)
                : widget.selected
                ? AppColors.secondary
                .withOpacity(0.18)
                : AppColors.background2,

            borderRadius:
            BorderRadius.circular(20),

            border: Border.all(
              color: widget.disabled
                  ? AppColors.emergency
                  .withOpacity(0.45)
                  : highlighted
                  ? AppColors.primary
                  : AppColors.border,

              width: highlighted ? 1.4 : 1,
            ),

            // Glow effect for active floors.
            boxShadow: [
              if ((widget.current ||
                  widget.selected) &&
                  !widget.disabled)
                BoxShadow(
                  color: AppColors.primary
                      .withOpacity(
                    widget.current
                        ? 0.32
                        : 0.16,
                  ),

                  blurRadius:
                  widget.current ? 22 : 14,

                  offset:
                  const Offset(0, 8),
                ),
            ],
          ),

          child: Stack(
            alignment: Alignment.center,

            children: [

              // Floor number text.
              Text(
                widget.disabled
                    ? '×'
                    : '${widget.floor}',

                style: TextStyle(
                  color: widget.disabled
                      ? AppColors.emergency
                      : widget.current
                      ? Colors.black
                      : Colors.white,

                  fontWeight:
                  FontWeight.w900,

                  fontSize: 20,
                ),
              ),

              // Queue indicator dot.
              if (widget.selected &&
                  !widget.current &&
                  !widget.disabled)

                Positioned(
                  top: 8,
                  right: 8,

                  child: Container(
                    width: 7,
                    height: 7,

                    decoration:
                    const BoxDecoration(
                      color:
                      AppColors.primary,

                      shape: BoxShape.circle,
                    ),
                  ),
                ),

              // Current floor indicator line.
              if (widget.current &&
                  !widget.disabled)

                Positioned(
                  bottom: 7,

                  child: Container(
                    width: 18,
                    height: 3,

                    decoration: BoxDecoration(
                      color: Colors.black
                          .withOpacity(0.55),

                      borderRadius:
                      BorderRadius.circular(
                          999),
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
// Panel Footer Widget
// Displays queue and status information.
// ============================================================

class _PanelFooter extends StatelessWidget {
  final bool disabled;
  final int queueCount;
  final String status;

  const _PanelFooter({
    required this.disabled,
    required this.queueCount,
    required this.status,
  });

  @override

  // Builds panel footer information section.
  Widget build(BuildContext context) {

    // Dynamic footer color.
    final Color color =
    disabled
        ? AppColors.emergency
        : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: AppColors.background2
            .withOpacity(0.72),

        borderRadius:
        BorderRadius.circular(20),

        border: Border.all(
          color: color.withOpacity(0.22),
        ),
      ),

      child: Row(
        children: [

          // Footer icon.
          Icon(
            disabled
                ? Icons.security_rounded
                : Icons
                .settings_input_component_rounded,

            color: color,
            size: 20,
          ),

          const SizedBox(width: 10),

          // Footer status text.
          Expanded(
            child: Text(
              disabled
                  ? 'Panel locked for passenger safety'
                  : '$queueCount queued request${queueCount == 1 ? '' : 's'} • $status',

              style: const TextStyle(
                color:
                AppColors.textSecondary,

                fontSize: 12,

                fontWeight:
                FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}