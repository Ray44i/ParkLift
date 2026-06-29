
// Authentication Provider

// This provider manages user authentication for the ParkLift
// Smart Parking Elevator System.
//
// Features:
// - Registers new users
// - Checks if email already exists
// - Logs users into the system
// - Stores the currently logged-in user
// - Handles user logout
//


import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../data/models/user_model.dart';

// Manages authentication state and user sessions.
class AuthProvider extends ChangeNotifier {
  // Stores the currently logged-in user.
  UserModel? _currentUser;

  // Public getter used by the UI to access current user data.
  UserModel? get currentUser => _currentUser;

  // Registers a new user account in the local SQLite database.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Open database connection.
      final db = await AppDatabase.instance.database;

      // Check if the email is already registered.
      final existingUser = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      // Prevent duplicate user accounts.
      if (existingUser.isNotEmpty) {
        return false;
      }

      // Create user model from registration input.
      final user = UserModel(
        name: name,
        email: email,
        password: password,
      );

      // Insert new user into the users table.
      await db.insert(
        'users',
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      return true;
    } catch (e) {
      // Return false if registration fails.
      return false;
    }
  }

  // Logs in a user by checking email and password.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      // Open database connection.
      final db = await AppDatabase.instance.database;

      // Search for user with matching email and password.
      final result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      // If user exists, save session and notify UI.
      if (result.isNotEmpty) {
        _currentUser = UserModel.fromMap(result.first);
        notifyListeners();
        return true;
      }

      // Login failed because credentials did not match.
      return false;
    } catch (e) {
      // Return false if login fails.
      return false;
    }
  }

  // Logs out the current user and clears the active session.
  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}