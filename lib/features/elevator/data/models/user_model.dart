// ============================================================
// User Model
// ------------------------------------------------------------
// This model represents application users inside the
// ParkLift Smart Parking Elevator System.
//
// Features:
// - Stores user account information
// - Converts user data into SQLite format
// - Rebuilds user objects from database records
//
// Technologies Used:
// - Dart Model Classes
// - SQLite Mapping
// - Object Serialization
// ============================================================

// Represents a registered user account.
class UserModel {

  // Unique database identifier.
  final int? id;

  // User full name.
  final String name;

  // User email address.
  final String email;

  // User account password.
  final String password;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
  });

  // Converts user object into SQLite map format.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
    };
  }

  // Creates a user object from SQLite database data.
  factory UserModel.fromMap(
      Map<String, dynamic> map,
      ) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
    );
  }
}