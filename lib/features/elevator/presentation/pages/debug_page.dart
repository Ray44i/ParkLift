// ============================================================
// Debug Monitor Page
// ------------------------------------------------------------
// This page acts as the system control room for monitoring
// elevator activities in real time.
//
// Features:
// - Displays current elevator status
// - Shows queue and movement information
// - Displays live event logs
// - Tracks emergency and safety events
//
// Technologies Used:
// - Flutter
// - Provider State Management
// - Live Timeline Monitoring
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../state/elevator_provider.dart';

// Real-time monitoring and debugging screen.
class DebugPage extends StatelessWidget {
  const DebugPage({super.key});

  @override

  // Builds the debug monitor user interface.
  Widget build(BuildContext context) {

    // Listen to elevator state updates.
    final elevator = context.watch<ElevatorProvider>();

    // Check whether emergency mode is active.
    final bool emergency = elevator.emergencyMode;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Control Room',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [

              // Top status overview section.
              Row(
                children: [
                  Expanded(
                    child: _StatusTile(
                      title: 'System Status',
                      value: elevator.statusText,
                      icon: Icons.monitor_heart_rounded,
                      danger: emergency,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _StatusTile(
                      title: 'Current Floor',
                      value: '${elevator.currentFloor}',
                      icon: Icons.layers_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Queue and movement information panel.
              _InfoCard(
                title: 'Queue & Movement',
                items: {
                  'Direction': elevator.directionSymbol,
                  'Active Queue': elevator.queue.isEmpty
                      ? 'Empty'
                      : elevator.queue.join(' → '),
                  'Floors Visited': elevator.visitedFloors.join(', '),
                  'Safety Mode': emergency
                      ? 'Emergency Lockdown'
                      : 'Safe',
                },
              ),

              const SizedBox(height: 14),

              // Live system logs section.
              Expanded(
                child: _LiveLogsPanel(
                  logs: elevator.logs,
                  emergency: emergency,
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
// Status Tile Widget
// Displays important elevator status information.
// ============================================================

class _StatusTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool danger;

  const _StatusTile({
    required this.title,
    required this.value,
    required this.icon,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {

    // Change tile color depending on emergency state.
    final Color color =
    danger ? AppColors.emergency : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),

        // Dynamic border color based on status.
        border: Border.all(
          color: danger
              ? AppColors.emergency
              : AppColors.border,
        ),

        boxShadow: [
          BoxShadow(
            color: color.withOpacity(
              danger ? 0.18 : 0.08,
            ),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Status icon.
          Icon(
            icon,
            color: color,
            size: 26,
          ),

          const SizedBox(height: 14),

          // Status title.
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 4),

          // Current status value.
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 19,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Information Card
// Displays queue and elevator movement details.
// ============================================================

class _InfoCard extends StatelessWidget {
  final String title;
  final Map<String, String> items;

  const _InfoCard({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Card header.
          const Row(
            children: [
              Icon(
                Icons.route_rounded,
                color: AppColors.primary,
                size: 22,
              ),

              SizedBox(width: 10),

              Text(
                'Queue & Movement',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Dynamically generated information rows.
          ...items.entries.map(
                (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [

                  // Information label.
                  Text(
                    entry.key,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),

                  const Spacer(),

                  // Information value.
                  Flexible(
                    child: Text(
                      entry.value,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Live Logs Panel
// Displays real-time elevator events and system logs.
// ============================================================

class _LiveLogsPanel extends StatelessWidget {
  final List<String> logs;
  final bool emergency;

  const _LiveLogsPanel({
    required this.logs,
    required this.emergency,
  });

  @override
  Widget build(BuildContext context) {

    // Change border color depending on system state.
    final Color borderColor =
    emergency
        ? AppColors.emergency
        : AppColors.border;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: emergency
                ? AppColors.emergency.withOpacity(0.20)
                : AppColors.primary.withOpacity(0.07),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Logs panel header.
          _LogsHeader(
            count: logs.length,
            emergency: emergency,
          ),

          const SizedBox(height: 16),

          // Display logs or empty state.
          Expanded(
            child: logs.isEmpty
                ? const _EmptyLogs()
                : ListView.builder(
              physics:
              const BouncingScrollPhysics(),
              itemCount: logs.length,
              itemBuilder: (context, index) {

                // Current log entry.
                final log = logs[index];

                return _TimelineLogTile(
                  message: log,
                  index: index,
                  isLast: index == logs.length - 1,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
// ============================================================
// Logs Header Widget
// Displays log statistics and monitoring status.
// ============================================================

class _LogsHeader extends StatelessWidget {
  final int count;
  final bool emergency;

  const _LogsHeader({
    required this.count,
    required this.emergency,
  });

  @override
  Widget build(BuildContext context) {

    // Dynamic color based on emergency state.
    final Color color =
    emergency
        ? AppColors.emergency
        : AppColors.primary;

    return Row(
      children: [

        // Header icon container.
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: color.withOpacity(0.36),
            ),
          ),
          child: Icon(
            emergency
                ? Icons.warning_rounded
                : Icons.terminal_rounded,
            color: color,
            size: 22,
          ),
        ),

        const SizedBox(width: 12),

        // Logs title and subtitle.
        const Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'Live System Timeline',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),

              SizedBox(height: 3),

              Text(
                'Real-time operational events',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        // Logs counter badge.
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: color.withOpacity(0.32),
            ),
          ),
          child: Text(
            '$count logs',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// Timeline Log Tile
// Displays a single event in the live timeline.
// ============================================================

class _TimelineLogTile extends StatelessWidget {
  final String message;
  final int index;
  final bool isLast;

  const _TimelineLogTile({
    required this.message,
    required this.index,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {

    // Determine visual style based on message type.
    final _LogStyle style = _styleFor(message);

    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [

        // Timeline indicator section.
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: style.color.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                  style.color.withOpacity(0.48),
                ),
              ),
              child: Icon(
                style.icon,
                color: style.color,
                size: 17,
              ),
            ),

            // Timeline connector line.
            if (!isLast)
              Container(
                width: 1.4,
                height: 34,
                color: AppColors.border
                    .withOpacity(0.7),
              ),
          ],
        ),

        const SizedBox(width: 12),

        // Timeline message card.
        Expanded(
          child: Container(
            margin:
            const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: style.color.withOpacity(0.07),
              borderRadius:
              BorderRadius.circular(18),
              border: Border.all(
                color:
                style.color.withOpacity(0.28),
              ),
            ),
            child: Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                // Event message text.
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                      fontSize: 12.5,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Event index number.
                Text(
                  '#${index + 1}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Assign colors and icons depending on log type.
  _LogStyle _styleFor(String message) {

    // Convert message to lowercase for comparisons.
    final lower = message.toLowerCase();

    // Emergency-related logs.
    if (lower.contains('emergency') ||
        lower.contains('lockdown')) {
      return const _LogStyle(
        color: AppColors.emergency,
        icon: Icons.warning_rounded,
      );
    }

    // Elevator movement logs.
    if (lower.contains('moving') ||
        lower.contains('passing')) {
      return const _LogStyle(
        color: AppColors.secondary,
        icon: Icons.swap_vert_rounded,
      );
    }

    // Door operation logs.
    if (lower.contains('door')) {
      return const _LogStyle(
        color: AppColors.warning,
        icon: Icons.meeting_room_rounded,
      );
    }

    // Queue and request logs.
    if (lower.contains('requested') ||
        lower.contains('queue')) {
      return const _LogStyle(
        color: AppColors.primary,
        icon: Icons.add_task_rounded,
      );
    }

    // Reset and return logs.
    if (lower.contains('reset') ||
        lower.contains('returned')) {
      return const _LogStyle(
        color: AppColors.primary,
        icon: Icons.restart_alt_rounded,
      );
    }

    // Default log style.
    return const _LogStyle(
      color: AppColors.primary,
      icon: Icons.check_circle_rounded,
    );
  }
}

// ============================================================
// Empty Logs Widget
// Displayed when there are no system events.
// ============================================================

class _EmptyLogs extends StatelessWidget {
  const _EmptyLogs();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No system events yet',
        style: TextStyle(
          color: AppColors.textSecondary
              .withOpacity(0.8),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ============================================================
// Log Style Model
// Stores icon and color information for timeline logs.
// ============================================================

class _LogStyle {
  final Color color;
  final IconData icon;

  const _LogStyle({
    required this.color,
    required this.icon,
  });
}