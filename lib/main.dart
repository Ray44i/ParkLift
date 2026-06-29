import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_colors.dart';

import 'features/elevator/presentation/pages/debug_page.dart';
import 'features/elevator/presentation/pages/history_page.dart';
import 'features/elevator/presentation/pages/home_page.dart';
import 'features/elevator/presentation/pages/login_page.dart';
import 'features/elevator/presentation/pages/register_page.dart';
import 'features/elevator/presentation/pages/settings_page.dart';
import 'features/elevator/presentation/pages/simulation_page.dart';
import 'features/elevator/presentation/pages/splash_page.dart';

import 'features/elevator/presentation/state/auth_provider.dart';
import 'features/elevator/presentation/state/elevator_provider.dart';
//  this is basically the main program
void main() {
  runApp(const SmartParkingElevatorApp());
}

class SmartParkingElevatorApp extends StatelessWidget {
  const SmartParkingElevatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ElevatorProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ParkLift',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.background,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.background,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
        routes: {
          AppRoutes.splash: (_) => const SplashPage(),
          AppRoutes.home: (_) => const HomePage(),
          AppRoutes.simulation: (_) => const SimulationPage(),
          AppRoutes.settings: (_) => const SettingsPage(),
          AppRoutes.debug: (_) => const DebugPage(),

          '/login': (_) => const LoginPage(),
          '/register': (_) => const RegisterPage(),
          '/history': (_) => const HistoryPage(),
        },
      ),
    );
  }
}