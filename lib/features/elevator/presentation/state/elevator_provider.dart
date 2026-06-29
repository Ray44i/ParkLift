
// Elevator Provider

// This provider controls the complete elevator simulation
// logic inside the ParkLift Smart Parking Elevator System.
//
// Features:
// - Handles elevator movement
// - Processes floor requests
// - Manages smart queue sorting
// - Controls emergency lockdown mode
// - Saves simulation history into SQLite
// - Plays sound effects
// - Tracks logs and statistics
// yani  controls everything
// Technologies Used:
// - Flutter ChangeNotifier
// - SQLite Database
// - AudioPlayers Package
// - Provider State Management
// ============================================================

import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import 'elevator_state.dart';

// Main provider responsible for elevator simulation logic.
class ElevatorProvider extends ChangeNotifier {

  // Current elevator floor position.
  int currentFloor = 1;

  // Maximum supported building floors.
  int maxFloors = AppConstants.defaultMaxFloors;

  // Current elevator operational status.
  ElevatorStatus status = ElevatorStatus.waiting;

  // Emergency lockdown state.
  bool emergencyMode = false;

  // Controls operational sound effects.
  bool soundEnabled = true;

  // Prevents duplicate queue processing.
  bool _isProcessing = false;

  // Total received elevator requests.
  int totalRequests = 0;

  // Successfully completed requests.
  int completedRequests = 0;

  // Total emergency activations.
  int emergencyCount = 0;

  // Current movement speed mode.
  String speedMode = 'Normal';

  // Elevator movement delay duration.
  Duration speed = const Duration(
    milliseconds: AppConstants.normalSpeedMs,
  );

  // Active floor request queue.
  final List<int> queue = [];

  // Stores all visited floors.
  final List<int> visitedFloors = [1];

  // System timeline and event logs.
  final List<String> logs = [
    '[System] System initialized',
  ];

  // Audio player for sound effects.
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Check whether elevator is moving.
  bool get isMoving =>
      status == ElevatorStatus.movingUp ||
          status == ElevatorStatus.movingDown;

  // Converts elevator status into readable text.
  String get statusText {
    switch (status) {
      case ElevatorStatus.waiting:
        return 'Waiting';

      case ElevatorStatus.movingUp:
        return 'Moving Up';

      case ElevatorStatus.movingDown:
        return 'Moving Down';

      case ElevatorStatus.slowingDown:
        return 'Slowing Down';

      case ElevatorStatus.doorOpening:
        return 'Door Opening';

      case ElevatorStatus.doorClosing:
        return 'Door Closing';

      case ElevatorStatus.emergencyLockdown:
        return 'Emergency Lockdown';
    }
  }

  // Returns elevator movement direction label.
  String get directionSymbol {
    switch (status) {
      case ElevatorStatus.movingUp:
        return 'Up';

      case ElevatorStatus.movingDown:
        return 'Down';

      case ElevatorStatus.emergencyLockdown:
        return 'Locked';

      default:
        return 'No Movement';
    }
  }

  // Plays elevator operational sounds.
  Future<void> _playSound(String fileName) async {
    if (!soundEnabled) return;

    try {
      await _audioPlayer.play(
        AssetSource('sounds/$fileName'),
        mode: PlayerMode.lowLatency,
      );
    } catch (_) {

      // Sound failures should never crash the system.
    }
  }

  // Saves simulation activity into SQLite database.
  Future<void> _saveHistory({
    required int floor,
    required String direction,
    required String status,
  }) async {
    try {

      // Open database connection.
      final db = await AppDatabase.instance.database;

      // Insert simulation record.
      await db.insert(
        'simulation_history',
        {
          'floor': floor,
          'direction': direction,
          'status': status,
          'created_at': DateTime.now().toString(),
        },
      );
    } catch (_) {

      // Database failures should never crash the system.
    }
  }

  // Adds a new floor request into the elevator queue.
  void addRequest(int floor) {

    // Ignore requests during emergency mode.
    if (emergencyMode) return;

    // Ignore invalid floor requests.
    if (floor < 1 || floor > maxFloors) return;

    // Handle requests for the current floor.
    if (floor == currentFloor &&
        status == ElevatorStatus.waiting) {

      _addLog('Already at floor $floor');

      _saveHistory(
        floor: currentFloor,
        direction: directionSymbol,
        status: 'Already at floor $floor',
      );

      notifyListeners();
      return;
    }

    // Prevent duplicate floor requests.
    if (queue.contains(floor)) {

      _addLog('Floor $floor already queued');

      _saveHistory(
        floor: currentFloor,
        direction: directionSymbol,
        status: 'Floor $floor already queued',
      );

      notifyListeners();
      return;
    }

    // Add request into queue.
    queue.add(floor);

    totalRequests++;

    // Play button press sound.
    _playSound('button_tap.mp3');

    // Sort queue intelligently.
    _sortQueueSmart();

    _addLog('Floor $floor requested');

    _saveHistory(
      floor: currentFloor,
      direction: directionSymbol,
      status: 'Floor $floor requested',
    );

    notifyListeners();

    // Start queue processing.
    _processQueue();
  }

  // Smart queue sorting algorithm based on movement direction.
  void _sortQueueSmart() {

    if (queue.length <= 1) return;

    // Prioritize upward requests.
    if (status == ElevatorStatus.movingUp) {

      final above =
      queue.where((floor) => floor >= currentFloor).toList()
        ..sort();

      final below =
      queue.where((floor) => floor < currentFloor).toList()
        ..sort((a, b) => b.compareTo(a));

      queue
        ..clear()
        ..addAll(above)
        ..addAll(below);

    }

    // Prioritize downward requests.
    else if (status == ElevatorStatus.movingDown) {

      final below =
      queue.where((floor) => floor <= currentFloor).toList()
        ..sort((a, b) => b.compareTo(a));

      final above =
      queue.where((floor) => floor > currentFloor).toList()
        ..sort();

      queue
        ..clear()
        ..addAll(below)
        ..addAll(above);

    }

    // Default nearest-floor sorting.
    else {

      queue.sort(
            (a, b) =>
            (a - currentFloor)
                .abs()
                .compareTo(
              (b - currentFloor).abs(),
            ),
      );
    }
  }

  // Main queue processing engine.
  Future<void> _processQueue() async {

    // Prevent duplicate processing.
    if (_isProcessing) return;

    // Only process while idle.
    if (status != ElevatorStatus.waiting) return;

    // Ignore empty queues.
    if (queue.isEmpty || emergencyMode) return;

    _isProcessing = true;

    try {

      // Continue processing while requests exist.
      while (queue.isNotEmpty && !emergencyMode) {

        _sortQueueSmart();

        // Current destination floor , like in which floor ur .
        final int targetFloor = queue.first;

        // Simulate door closing.
        status = ElevatorStatus.doorClosing;

        _addLog('Cabin secured at floor $currentFloor');

        await _saveHistory(
          floor: currentFloor,
          direction: directionSymbol,
          status:
          'Cabin secured at floor $currentFloor',
        );

        notifyListeners();

        await Future.delayed(
          const Duration(milliseconds: 550),
        );

        if (emergencyMode) return;

        // Determine movement direction.
        if (targetFloor > currentFloor) {

          status = ElevatorStatus.movingUp;

          _addLog('Moving up to floor $targetFloor');

          await _saveHistory(
            floor: currentFloor,
            direction: 'Up',
            status:
            'Moving up to floor $targetFloor',
          );

        } else if (targetFloor < currentFloor) {

          status = ElevatorStatus.movingDown;

          _addLog(
              'Moving down to floor $targetFloor');

          await _saveHistory(
            floor: currentFloor,
            direction: 'Down',
            status:
            'Moving down to floor $targetFloor',
          );

        } else {

          // Handle same-floor stop.
          status = ElevatorStatus.slowingDown;

          await _saveHistory(
            floor: currentFloor,
            direction: directionSymbol,
            status:
            'Preparing to stop at floor $currentFloor',
          );
        }

        notifyListeners();

        // Elevator movement simulation loop.
        while (
        currentFloor != targetFloor &&
            !emergencyMode) {

          // Slow down near destination floor.
          final bool isNearTarget =
              (targetFloor - currentFloor).abs() == 1;

          final Duration movementDelay =
          isNearTarget
              ? Duration(
            milliseconds:
            speed.inMilliseconds + 280,
          )
              : speed;

          await Future.delayed(movementDelay);

          // Move elevator upward.
          if (status ==
              ElevatorStatus.movingUp) {

            currentFloor++;

          }

          // Move elevator downward.
          else if (status ==
              ElevatorStatus.movingDown) {

            currentFloor--;
          }

          // Store newly visited floors.
          if (!visitedFloors.contains(currentFloor)) {
            visitedFloors.add(currentFloor);
          }

          // Handle arrival events.
          if (currentFloor == targetFloor) {

            _addLog(
                'Arrived at floor $currentFloor');

            await _saveHistory(
              floor: currentFloor,
              direction: directionSymbol,
              status:
              'Arrived at floor $currentFloor',
            );

          } else {

            // Handle passing floors.
            _addLog(
                'Passing floor $currentFloor');

            await _saveHistory(
              floor: currentFloor,
              direction: directionSymbol,
              status:
              'Passing floor $currentFloor',
            );
          }

          notifyListeners();
        }

        if (emergencyMode) return;

        // Simulate elevator slowing down.
        status = ElevatorStatus.slowingDown;

        _addLog(
            'Slowing down near floor $currentFloor');

        await _saveHistory(
          floor: currentFloor,
          direction: directionSymbol,
          status:
          'Slowing down near floor $currentFloor',
        );

        notifyListeners();

        await Future.delayed(
          const Duration(milliseconds: 700),
        );

        if (emergencyMode) return;

        // Simulate door opening.
        status = ElevatorStatus.doorOpening;

        _playSound('elevator_ding.mp3');

        _addLog(
            'Doors opening at floor $currentFloor');

        await _saveHistory(
          floor: currentFloor,
          direction: directionSymbol,
          status:
          'Doors opening at floor $currentFloor',
        );

        notifyListeners();

        await Future.delayed(
          const Duration(seconds: 2),
        );

        // Remove completed request.
        if (queue.isNotEmpty) {
          queue.removeAt(0);
          completedRequests++;
        }

        // Simulate door closing.
        status = ElevatorStatus.doorClosing;

        _addLog(
            'Doors closing at floor $currentFloor');

        await _saveHistory(
          floor: currentFloor,
          direction: directionSymbol,
          status:
          'Doors closing at floor $currentFloor',
        );

        notifyListeners();

        await Future.delayed(
          const Duration(milliseconds: 600),
        );

        // Return system to waiting state.
        status = ElevatorStatus.waiting;

        _addLog('System waiting');

        await _saveHistory(
          floor: currentFloor,
          direction: directionSymbol,
          status: 'System waiting',
        );

        notifyListeners();
      }
    } finally {

      // Unlock processing state.
      _isProcessing = false;

      // Continue processing remaining requests.
      if (!emergencyMode && queue.isNotEmpty) {
        _processQueue();
      }
    }
  }

  // Activates emergency lockdown mode.
  void emergencyStop() {

    if (emergencyMode) return;

    emergencyMode = true;

    emergencyCount++;

    // Clear all pending requests.
    queue.clear();

    // Lock elevator system.
    status = ElevatorStatus.emergencyLockdown;

    // Play emergency alarm.
    _playSound('emergency_alarm.mp3');

    _addLog('EMERGENCY LOCKDOWN ACTIVATED');

    _saveHistory(
      floor: currentFloor,
      direction: 'Locked',
      status: 'Emergency Lockdown',
    );

    notifyListeners();
  }

  // Restores the simulation system to default state.
  void resetSystem() {

    currentFloor = 1;

    queue.clear();

    // Reset visited floors.
    visitedFloors
      ..clear()
      ..add(1);

    // Reset logs.
    logs
      ..clear()
      ..add('[System] System reset');

    emergencyMode = false;

    _isProcessing = false;

    status = ElevatorStatus.waiting;

    totalRequests = 0;
    completedRequests = 0;
    emergencyCount = 0;

    // Restore default speed.
    speedMode = 'Normal';

    speed = const Duration(
      milliseconds: AppConstants.normalSpeedMs,
    );

    _addLog('Elevator returned to lobby');

    _saveHistory(
      floor: currentFloor,
      direction: 'Reset',
      status: 'System Reset',
    );

    notifyListeners();
  }

  // Updates maximum building floors.
  void updateMaxFloors(double value) {

    maxFloors = value.round();

    // Prevent elevator from exceeding limits.
    if (currentFloor > maxFloors) {
      currentFloor = maxFloors;
    }

    // Remove invalid queued floors.
    queue.removeWhere(
          (floor) => floor > maxFloors,
    );

    _sortQueueSmart();

    _addLog(
        'Max floors changed to $maxFloors');

    _saveHistory(
      floor: currentFloor,
      direction: 'Settings',
      status:
      'Max floors changed to $maxFloors',
    );

    notifyListeners();
  }

  // Updates elevator movement speed mode.
  void updateSpeed(String mode) {

    speedMode = mode;

    // Configure movement speed.
    if (mode == 'Slow') {

      speed = const Duration(
        milliseconds:
        AppConstants.slowSpeedMs,
      );

    } else if (mode == 'Fast') {

      speed = const Duration(
        milliseconds:
        AppConstants.fastSpeedMs,
      );

    } else {

      speed = const Duration(
        milliseconds:
        AppConstants.normalSpeedMs,
      );
    }

    _addLog('Speed changed to $mode');

    _saveHistory(
      floor: currentFloor,
      direction: 'Settings',
      status: 'Speed changed to $mode',
    );

    notifyListeners();
  }

  // Enables or disables elevator sounds.
  void toggleSound(bool value) {

    soundEnabled = value;

    _addLog(
      value
          ? 'Sound enabled'
          : 'Sound disabled',
    );

    _saveHistory(
      floor: currentFloor,
      direction: 'Settings',
      status: value
          ? 'Sound enabled'
          : 'Sound disabled',
    );

    notifyListeners();
  }

  // Adds timestamped system logs.
  void _addLog(String message) {

    final now = DateTime.now();

    final hour =
    now.hour.toString().padLeft(2, '0');

    final minute =
    now.minute.toString().padLeft(2, '0');

    final second =
    now.second.toString().padLeft(2, '0');

    // Insert newest logs at the top.
    logs.insert(
      0,
      '[$hour:$minute:$second] $message',
    );

    // Limit total log count.
    if (logs.length > 40) {
      logs.removeLast();
    }
  }

  @override

  // Dispose audio player resources.
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}