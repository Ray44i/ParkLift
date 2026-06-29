
// Elevator Status Enum

// This enum defines all possible operational states
// of the elevator inside the ParkLift simulation.
//
// States:
// - waiting            -> Elevator is idle
// - movingUp           -> Elevator is moving upward
// - movingDown         -> Elevator is moving downward
// - slowingDown        -> Elevator is reducing speed near target
// - doorOpening        -> Elevator doors are opening
// - doorClosing        -> Elevator doors are closing
// - emergencyLockdown  -> Emergency mode is active
//
// Technologies Used:
// - Dart Enum
// - State Management Logic


// Represents all elevator operational states.
enum ElevatorStatus {

  // Elevator is currently idle.
  waiting,

  // Elevator is moving upward.
  movingUp,

  // Elevator is moving downward.
  movingDown,

  // Elevator is slowing before stopping.
  slowingDown,

  // Elevator doors are opening.
  doorOpening,

  // Elevator doors are closing.
  doorClosing,

  // Emergency lockdown mode is active.
  emergencyLockdown,
}