// ============================================================
// Register Page
// ------------------------------------------------------------
// This page allows users to create a new ParkLift account.
//
// Features:
// - User registration
// - Form validation
// - Password visibility toggle
// - Authentication integration
// - Navigation to login page
//
// Technologies Used:
// - Flutter Forms
// - Provider Authentication
// - Custom Input Components
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_provider.dart';

// Main registration screen of the application.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  // Form key used for validating registration fields.
  final _formKey = GlobalKey<FormState>();

  // Controllers for user input fields.
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Controls loading state during registration.
  bool _isLoading = false;

  // Controls password visibility state.
  bool _obscurePassword = true;

  // Application theme colors.
  static const Color _bg = Color(0xFF071820);
  static const Color _card = Color(0xFF0F2230);
  static const Color _primary = Color(0xFF12E0B0);
  static const Color _textSoft = Color(0xFF9EB6C2);

  @override

  // Dispose text controllers to prevent memory leaks.
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Handles account registration process.
  Future<void> _register() async {

    // Validate form before submission.
    if (!_formKey.currentState!.validate()) return;

    // Enable loading state.
    setState(() => _isLoading = true);

    // Attempt account registration.
    final success =
    await context.read<AuthProvider>().register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password:
      _passwordController.text.trim(),
    );

    if (!mounted) return;

    // Disable loading state.
    setState(() => _isLoading = false);

    // Registration successful.
    if (success) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('Account created successfully'),
        ),
      );

      // Navigate to login page.
      Navigator.pushReplacementNamed(
        context,
        '/login',
      );

    } else {

      // Show registration error.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email already exists'),
        ),
      );
    }
  }

  @override

  // Builds the registration page user interface.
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

                    // Registration icon section.
                    Container(
                      height: 58,
                      width: 58,

                      decoration: BoxDecoration(
                        color: _primary,

                        borderRadius:
                        BorderRadius.circular(
                            18),
                      ),

                      child: const Icon(
                        Icons
                            .person_add_alt_1_rounded,
                        color: Colors.black,
                        size: 30,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Page title.
                    const Text(
                      'Create Account',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Page description text.
                    const Text(
                      'Register to track simulations, monitor activity, and save elevator history.',
                      style: TextStyle(
                        color: _textSoft,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Full name input field.
                    _InputField(
                      controller:
                      _nameController,

                      label: 'Full Name',

                      icon:
                      Icons.person_rounded,

                      validator: (value) {

                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Name is required';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Email address input field.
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

                        if (value.trim().length <
                            6) {
                          return 'Password must be at least 6 characters';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 26),

                    // Registration action button.
                    SizedBox(
                      width: double.infinity,
                      height: 56,

                      child: ElevatedButton(
                        onPressed:
                        _isLoading
                            ? null
                            : _register,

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

                        // Loading indicator during registration.
                            ? const SizedBox(
                          height: 22,
                          width: 22,

                          child:
                          CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.black,
                          ),
                        )

                        // Registration button text.
                            : const Text(
                          'Create Account',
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

                    // Navigate to login page section.
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,

                      children: [
                        const Text(
                          'Already have an account? ',
                          style: TextStyle(
                            color: _textSoft,
                          ),
                        ),

                        GestureDetector(
                          onTap: () {

                            Navigator
                                .pushReplacementNamed(
                              context,
                              '/login',
                            );
                          },

                          child: const Text(
                            'Login',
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
// Used for registration form fields.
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

  // Builds reusable form input field.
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

        // Field label text.
        labelText: label,

        labelStyle:
        const TextStyle(color: _textSoft),

        // Leading field icon.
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