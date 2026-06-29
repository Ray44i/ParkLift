// ============================================================
// Login Page
// ------------------------------------------------------------
// This page allows users to log into the ParkLift
// Smart Parking Elevator System.
//
// Features:
// - User authentication
// - Email and password validation
// - Password visibility toggle
// - Loading state handling
// - Navigation to registration page
//
// Technologies Used:
// - Flutter Forms
// - Provider Authentication
// - Custom Input Components
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_provider.dart';

// Main login screen of the application.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  // Form key used for validation.
  final _formKey = GlobalKey<FormState>();

  // Controllers for login input fields.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Controls loading state during login process.
  bool _isLoading = false;

  // Controls password visibility.
  bool _obscurePassword = true;

  // Application theme colors.
  static const Color _bg = Color(0xFF071820);
  static const Color _card = Color(0xFF0F2230);
  static const Color _primary = Color(0xFF12E0B0);
  static const Color _textSoft = Color(0xFF9EB6C2);

  @override

  // Dispose controllers to prevent memory leaks.
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Handles user login process.
  Future<void> _login() async {

    // Validate form fields before login.
    if (!_formKey.currentState!.validate()) return;

    // Enable loading indicator.
    setState(() => _isLoading = true);

    // Attempt user authentication.
    final success =
    await context.read<AuthProvider>().login(
      email: _emailController.text.trim(),
      password:
      _passwordController.text.trim(),
    );

    if (!mounted) return;

    // Disable loading indicator.
    setState(() => _isLoading = false);

    // Navigate on successful login.
    if (success) {

      Navigator.pushReplacementNamed(
        context,
        '/home',
      );

    } else {

      // Show error message on failed login.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('Invalid email or password'),
        ),
      );
    }
  }

  @override

  // Builds the login page user interface.
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Container(
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: _card,

                borderRadius:
                BorderRadius.circular(28),

                border: Border.all(
                  color:
                  Colors.white.withOpacity(0.08),
                ),

                boxShadow: [
                  BoxShadow(
                    color:
                    _primary.withOpacity(0.14),
                    blurRadius: 30,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    // Application logo section.
                    Container(
                      height: 58,
                      width: 58,

                      decoration: BoxDecoration(
                        color: _primary,

                        borderRadius:
                        BorderRadius.circular(
                            18),
                      ),

                      child: const Center(
                        child: Text(
                          'P',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 28,
                            fontWeight:
                            FontWeight.w900,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Welcome title.
                    const Text(
                      'Welcome Back',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Login description text.
                    const Text(
                      'Login to continue managing your smart parking elevator system.',
                      style: TextStyle(
                        color: _textSoft,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Email input field.
                    _InputField(
                      controller:
                      _emailController,
                      label: 'Email Address',
                      icon:
                      Icons.email_rounded,

                      keyboardType:
                      TextInputType
                          .emailAddress,

                      validator: (value) {

                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Email is required';
                        }

                        if (!value.contains('@')) {
                          return 'Enter a valid email';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Password input field.
                    _InputField(
                      controller:
                      _passwordController,

                      label: 'Password',

                      icon:
                      Icons.lock_rounded,

                      obscureText:
                      _obscurePassword,

                      // Password visibility toggle button.
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons
                              .visibility_off_rounded
                              : Icons
                              .visibility_rounded,

                          color: _textSoft,
                        ),

                        onPressed: () {

                          // Toggle password visibility.
                          setState(() {
                            _obscurePassword =
                            !_obscurePassword;
                          });
                        },
                      ),

                      validator: (value) {

                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Password is required';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 26),

                    // Login action button.
                    SizedBox(
                      width: double.infinity,
                      height: 56,

                      child: ElevatedButton(
                        onPressed:
                        _isLoading
                            ? null
                            : _login,

                        style:
                        ElevatedButton.styleFrom(
                          backgroundColor:
                          _primary,

                          foregroundColor:
                          Colors.black,

                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                                18),
                          ),
                        ),

                        child: _isLoading

                        // Loading indicator.
                            ? const SizedBox(
                          height: 22,
                          width: 22,

                          child:
                          CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.black,
                          ),
                        )

                        // Login button text.
                            : const Text(
                          'Login',
                          style: TextStyle(
                            fontWeight:
                            FontWeight
                                .w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Navigate to registration page.
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,

                      children: [
                        const Text(
                          'New to ParkLift? ',
                          style: TextStyle(
                            color: _textSoft,
                          ),
                        ),

                        GestureDetector(
                          onTap: () {

                            Navigator
                                .pushReplacementNamed(
                              context,
                              '/register',
                            );
                          },

                          child: const Text(
                            'Create account',
                            style: TextStyle(
                              color: _primary,
                              fontWeight:
                              FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Reusable Input Field Widget
// Used for authentication form fields.
// ============================================================

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;

  const _InputField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.suffixIcon,
  });

  // Theme colors for input fields.
  static const Color _primary =
  Color(0xFF12E0B0);

  static const Color _textSoft =
  Color(0xFF9EB6C2);

  @override

  // Builds reusable input field widget.
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,

      obscureText: obscureText,

      keyboardType: keyboardType,

      validator: validator,

      style: const TextStyle(
        color: Colors.white,
      ),

      decoration: InputDecoration(

        // Input label text.
        labelText: label,

        labelStyle:
        const TextStyle(color: _textSoft),

        // Prefix icon.
        prefixIcon: Icon(
          icon,
          color: _primary,
        ),

        // Optional suffix widget.
        suffixIcon: suffixIcon,

        filled: true,

        fillColor:
        Colors.white.withOpacity(0.045),

        // Default border style.
        border: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(18),

          borderSide: BorderSide(
            color:
            Colors.white.withOpacity(0.08),
          ),
        ),

        // Enabled border style.
        enabledBorder: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(18),

          borderSide: BorderSide(
            color:
            Colors.white.withOpacity(0.08),
          ),
        ),

        // Focused border style.
        focusedBorder: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(18),

          borderSide: const BorderSide(
            color: _primary,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}