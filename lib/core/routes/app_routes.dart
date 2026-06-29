// ============================================================
// Application Routes
// ------------------------------------------------------------
// This class stores all named navigation routes used
// throughout the ParkLift Smart Parking Elevator System.
//
// Features:
// - Centralized route management
// - Cleaner navigation handling
// - Prevents route name duplication
// - Improves application maintainability
//
// Technologies Used:
// - Flutter Named Routes
// - Static Route Constants
// ============================================================

// Stores all application route paths.
class AppRoutes {

  // ============================================================
  // Authentication Routes
  // ============================================================

  // Initial splash screen route.
  static const String splash = '/';

  // User login page route.
  static const String login = '/login';

  // User registration page route.
  static const String register = '/register';



  // Home dashboard page route.
  static const String home = '/home';

  // Elevator simulation page route.
  static const String simulation = '/simulation';

  // Elevator settings page route.
  static const String settings = '/settings';

  // Simulation history page route.
  static const String history = '/history';

  // System debug monitor page route.
  static const String debug = '/debug';
}