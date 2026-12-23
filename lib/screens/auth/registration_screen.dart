import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _auth = AuthService();
  final _firestore = FirestoreService();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;

  late User? currentUser = _auth.currentUser;

  // Registration function
  Future<void> registerUser() async {
    if (isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Create Firebase Authentication account
      if (currentUser == null) {
        final result = await _auth.register(
          emailController.text.trim(),
          passwordController.text,
        );

        if (!mounted) return;

        currentUser = result.user;

        passwordController.clear();
        confirmPasswordController.clear();
      }

      if (currentUser == null || _auth.currentUser?.uid != currentUser!.uid) {
        throw StateError('Please login again.');
      }

      // Save user details in Firestore
      final created = await _firestore.createProfile(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            created
                ? 'Profile saved successfully!'
                : 'Your profile already exists.',
          ),
          backgroundColor: AppTheme.primaryColor,
        ),
      );

      Navigator.pushReplacementNamed(context, '/login');
    } on FirebaseAuthException catch (e) {
      String message;

      if (e.code == 'email-already-in-use') {
        message = 'This email is already registered. Please login.';
      } else if (e.code == 'weak-password') {
        message = 'Please enter a stronger password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email.';
      } else if (e.code == 'network-request-failed') {
        message = 'Please check your internet connection.';
      } else {
        message = 'Registration failed. Please try again.';
      }

      showError(message);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        showError('Permission denied. Check Firestore rules.');
      } else {
        showError('Unable to save profile. Please retry.');
      }
    } catch (e) {
      showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Display error message
  void showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNewUser = currentUser == null;

    return Scaffold(
      appBar: AppBar(),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Container(
              constraints: const BoxConstraints(maxWidth: 470),

              padding: const EdgeInsets.all(28),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),

                border: Border.all(color: const Color(0xFFE1E6D8)),
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    // Arrow Logo
                    Center(
                      child: Image.asset('assets/images/logo.png', width: 180),
                    ),

                    const SizedBox(height: 30),

                    // Heading
                    Text(
                      isNewUser
                          ? 'Create your account'
                          : 'Complete your profile',

                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textColor,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      isNewUser
                          ? 'Join Arrow and discover our kitchen solutions.'
                          : currentUser?.email ?? '',

                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Full Name
                    TextFormField(
                      controller: nameController,
                      enabled: !isLoading,

                      keyboardType: TextInputType.name,

                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your name';
                        }

                        if (value.trim().length > 100) {
                          return 'Name is too long';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Email Address
                    if (isNewUser) ...[
                      TextFormField(
                        controller: emailController,
                        enabled: !isLoading,

                        keyboardType: TextInputType.emailAddress,

                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }

                          if (!RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          ).hasMatch(value.trim())) {
                            return 'Enter a valid email';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),
                    ],

                    // Mobile Number
                    TextFormField(
                      controller: phoneController,
                      enabled: !isLoading,

                      keyboardType: TextInputType.phone,

                      decoration: const InputDecoration(
                        labelText: 'Mobile Number (Optional)',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return null;
                        }

                        if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                          return 'Enter a 10-digit mobile number';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    if (isNewUser) ...[
                      // Password
                      TextFormField(
                        controller: passwordController,
                        enabled: !isLoading,

                        obscureText: hidePassword,

                        decoration: InputDecoration(
                          labelText: 'Password',

                          prefixIcon: const Icon(Icons.lock_outline),

                          suffixIcon: IconButton(
                            icon: Icon(
                              hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),

                            onPressed: () {
                              setState(() {
                                hidePassword = !hidePassword;
                              });
                            },
                          ),
                        ),

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a password';
                          }

                          if (value.length < 8) {
                            return 'Minimum 8 characters required';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Confirm Password
                      TextFormField(
                        controller: confirmPasswordController,
                        enabled: !isLoading,

                        obscureText: hideConfirmPassword,

                        decoration: InputDecoration(
                          labelText: 'Confirm Password',

                          prefixIcon: const Icon(Icons.lock_outline),

                          suffixIcon: IconButton(
                            icon: Icon(
                              hideConfirmPassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),

                            onPressed: () {
                              setState(() {
                                hideConfirmPassword = !hideConfirmPassword;
                              });
                            },
                          ),
                        ),

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }

                          if (value != passwordController.text) {
                            return 'Passwords do not match';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),
                    ],

                    const SizedBox(height: 10),

                    // Registration Button
                    ElevatedButton(
                      onPressed: isLoading ? null : registerUser,

                      child: isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,

                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              isNewUser ? 'Create Account' : 'Save Profile',

                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),

                    const SizedBox(height: 15),

                    // Login Navigation
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              Navigator.pushReplacementNamed(context, '/login');
                            },

                      child: Text(
                        isNewUser
                            ? 'Already have an account? Login'
                            : 'Back to account',
                      ),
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
