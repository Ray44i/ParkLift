
// Application Constants

// This class stores all fixed application configuration
// values used throughout the ParkLift Smart Parking
// Elevator System.
//
// Features:
// - Centralized application settings
// - Elevator simulation configuration
// - Speed configuration values
// - System limits and defaults
//
// Technologies Used:
// - Dart Static Constants
// - Global Configuration Management


// Stores reusable application constant values.
class AppConstants {


  // Application Information


  // Main application name.
  static const String appName =
      'Smart Parking Elevator';

  // Application subtitle description.
  static const String appSubtitle =
      'Advanced Elevator Simulation System';

  // ============================================================
  // Elevator Building Configuration
  // ============================================================

  // Default building floor count.
  static const int defaultMaxFloors = 6;

  // Minimum allowed building floors.
  static const int minFloors = 3;

  // Maximum allowed building floors.
  static const int maxFloors = 12;


  // Elevator Movement Speed Configuration


  // Default elevator movement speed.
  static const int normalSpeedMs = 700;

  // Slow elevator movement speed.
  static const int slowSpeedMs = 1100;

  // Fast elevator movement speed.
  static const int fastSpeedMs = 400;
}