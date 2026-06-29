// ============================================================
// Queue Viewer Widget
// ------------------------------------------------------------
// This widget displays real-time elevator queue information
// and operational statistics inside the ParkLift system.
//
// Features:
// - Displays elevator direction
// - Shows current floor
// - Displays active queue requests
// - Tracks completed requests
// - Displays emergency statistics
//
// Technologies Used:
// - Flutter Widgets
// - Real-Time State Monitoring
// - Custom Dashboard Components
// ============================================================

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

// Main queue and statistics monitoring widget.
class QueueViewerWidget extends StatelessWidget {

  // Active elevator queue requests.
  final List<int> queue;

  // Current elevator floor.
  final int currentFloor;

  // Current elevator direction.
  final String direction;

  // Current system operational status.
  final String status;

  // Total received requests.
  final int totalRequests;

  // Total completed requests.
  final int completedRequests;

  // Total visited floors.
  final int visitedFloors;

  // Total emergency activations.
  final int emergencyCount;

  const QueueViewerWidget({
    super.key,
    required this.queue,
    required this.currentFloor,
    required this.direction,
    required this.status,
    required this.totalRequests,
    required this.completedRequests,
    required this.visitedFloors,
    required this.emergencyCount,
  });

  @override

  // Builds queue monitoring interface.
  Widget build(BuildContext context) {

    // Detect emergency system mode.
    final bool emergencyMode =
    status
        .toLowerCase()
        .contains('emergency');

    return Container(
      margin:
      const EdgeInsets.symmetric(
          horizontal: 16),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AppColors.surface,

        borderRadius:
        BorderRadius.circular(26),

        border: Border.all(

          // Dynamic border color.
          color: emergencyMode
              ? AppColors.emergency
              : AppColors.border,
        ),

        // Dashboard shadow effect.
        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(0.08),

            blurRadius: 18,

            offset: const Offset(0, 10),
          ),
        ],
      ),

      child: Column(
        children: [

          // ============================================================
          // Elevator status overview section.
          // ============================================================

          Row(
            children: [

              // Elevator direction info.
              _MiniInfo(
                title: 'Direction',
                value: direction,
              ),

              const SizedBox(width: 10),

              // Current floor info.
              _MiniInfo(
                title: 'Current Floor',
                value: '$currentFloor',
              ),

              const SizedBox(width: 10),

              // System status info.
              _MiniInfo(
                title: 'System Status',
                value: status,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ============================================================
          // Active queue section.
          // ============================================================

          Row(
            children: [

              // Queue icon.
              const Icon(
                Icons.alt_route_rounded,
                size: 18,
                color: AppColors.primary,
              ),

              const SizedBox(width: 8),

              // Queue title.
              const Text(
                'Active Queue',
                style: TextStyle(
                  color:
                  AppColors.textSecondary,

                  fontWeight:
                  FontWeight.w800,
                ),
              ),

              const SizedBox(width: 10),

              // Active queue values.
              Expanded(
                child: Text(

                  // Show empty state if queue is empty.
                  queue.isEmpty
                      ? 'No active requests'
                      : queue.join('   →   '),

                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight:
                    FontWeight.w900,
                    letterSpacing: 0.2,
                  ),

                  overflow:
                  TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ============================================================
          // Elevator statistics section.
          // ============================================================

          Row(
            children: [

              // Total requests counter.
              _StatChip(
                title: 'Requests',
                value: '$totalRequests',
              ),

              const SizedBox(width: 8),

              // Completed requests counter.
              _StatChip(
                title: 'Requests Completed',
                value: '$completedRequests',
              ),

              const SizedBox(width: 8),

              // Visited floors counter.
              _StatChip(
                title: 'Floors Visited',
                value: '$visitedFloors',
              ),

              const SizedBox(width: 8),

              // Emergency activations counter.
              _StatChip(
                title: 'Emergency Stops',
                value: '$emergencyCount',

                danger: emergencyCount > 0,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Mini Information Card Widget
// Displays small operational information cards.
// ============================================================

class _MiniInfo extends StatelessWidget {
  final String title;
  final String value;

  const _MiniInfo({
    required this.title,
    required this.value,
  });

  @override

  // Builds mini information card.
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 64,

        padding:
        const EdgeInsets.symmetric(
            horizontal: 10),

        decoration: BoxDecoration(
          color: AppColors.background2,

          borderRadius:
          BorderRadius.circular(18),

          border: Border.all(
            color: AppColors.border,
          ),
        ),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            // Information title.
            Text(
              title,

              maxLines: 1,

              overflow:
              TextOverflow.ellipsis,

              style: const TextStyle(
                color:
                AppColors.textSecondary,

                fontSize: 10,

                fontWeight:
                FontWeight.w600,
              ),
            ),

            const SizedBox(height: 4),

            // Information value.
            Text(
              value,

              overflow:
              TextOverflow.ellipsis,

              style: const TextStyle(
                color: AppColors.primary,

                fontWeight:
                FontWeight.w900,

                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Statistics Chip Widget
// Displays elevator operational statistics.
// ============================================================

class _StatChip extends StatelessWidget {
  final String title;
  final String value;
  final bool danger;

  const _StatChip({
    required this.title,
    required this.value,
    this.danger = false,
  });

  @override

  // Builds statistics chip widget.
  Widget build(BuildContext context) {

    // Dynamic statistic color.
    final Color color =
    danger
        ? AppColors.emergency
        : AppColors.primary;

    return Expanded(
      child: Container(
        padding:
        const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 6,
        ),

        decoration: BoxDecoration(
          color:
          color.withOpacity(0.08),

          borderRadius:
          BorderRadius.circular(18),

          border: Border.all(
            color:
            color.withOpacity(0.25),
          ),
        ),

        child: Column(
          children: [

            // Statistic value.
            Text(
              value,

              style: TextStyle(
                color: color,

                fontWeight:
                FontWeight.w900,

                fontSize: 16,
              ),
            ),

            const SizedBox(height: 4),

            // Statistic title.
            Text(
              title,

              textAlign: TextAlign.center,

              maxLines: 2,

              overflow:
              TextOverflow.ellipsis,

              style: const TextStyle(
                color:
                AppColors.textSecondary,

                fontSize: 9.5,

                fontWeight:
                FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}