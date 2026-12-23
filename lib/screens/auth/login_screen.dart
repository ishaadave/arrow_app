import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/auth_service.dart';
import '../../services/enquiry_push.dart';

import '../../utils/app_theme.dart';

import '../common/role_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ==========================================
  // AUTHENTICATION SERVICE
  // ==========================================

  final AuthService _auth = AuthService();

  // Form keys

  final _formKey = GlobalKey<FormState>();

  final _emailKey = GlobalKey<FormFieldState<String>>();

  // Text controllers

  final _email = TextEditingController();

  final _password = TextEditingController();

  // State variables

  bool _hidden = true;

  bool _busy = false;

  String? _error;

  String? _notice;

  // Authentication Stream

  late final Stream<User?> _session = _auth.authStateChanges;

  // ==========================================
  // LOGIN FUNCTION
  // ==========================================

  Future<void> _login() async {
    if (_busy) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });

    try {
      await _auth.login(_email.text.trim(), _password.text);

      if (!mounted) return;

      _password.clear();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        if (e.code == 'invalid-email') {
          _error = 'Please enter a valid email address.';
        } else if (e.code == 'user-not-found' ||
            e.code == 'wrong-password' ||
            e.code == 'invalid-credential') {
          _error = 'Incorrect email or password.';
        } else if (e.code == 'user-disabled') {
          _error = 'This account has been disabled.';
        } else if (e.code == 'network-request-failed') {
          _error = 'Please check your internet connection.';
        } else if (e.code == 'too-many-requests') {
          _error = 'Too many attempts. Please try again later.';
        } else {
          _error = 'Login failed. Please try again.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // ==========================================
  // FORGOT PASSWORD FUNCTION
  // ==========================================

  Future<void> _forgotPassword() async {
    if (_busy) return;

    if (!_emailKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });

    try {
      await _auth.forgotPassword(_email.text.trim());

      if (!mounted) return;

      setState(() {
        _notice =
            'If an account exists, check your email '
            'for a password reset link.';
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        if (e.code == 'invalid-email') {
          _error = 'Please enter a valid email address.';
        } else if (e.code == 'user-not-found') {
          _notice =
              'If an account exists, check your email '
              'for a password reset link.';
        } else if (e.code == 'network-request-failed') {
          _error = 'Please check your internet connection.';
        } else {
          _error = 'Unable to send reset email. Try again.';
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // ==========================================
  // LOGOUT FUNCTION
  // ==========================================

  Future<void> _logout() async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _hidden = true;
    });

    try {
      // Clear login fields

      _email.clear();

      _password.clear();

      // Remove notification registration

      await EnquiryPush.beforeLogout();

      // Firebase logout

      await _auth.logout();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to logout. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // ==========================================
  // DISPOSE CONTROLLERS
  // ==========================================

  @override
  void dispose() {
    _email.dispose();

    _password.dispose();

    super.dispose();
  }

  // ==========================================
  // MAIN LOGIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _session,

      initialData: _auth.currentUser,

      builder: (context, snapshot) {
        // Authentication error

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Unable to load authentication status.')),
          );
        }

        // Authentication loading

        if (snapshot.connectionState == ConnectionState.waiting &&
            snapshot.data == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            ),
          );
        }

        final user = snapshot.data;

        // ======================================
        // AUTHENTICATED USER DASHBOARD
        // ======================================

        if (user != null) {
          return Scaffold(
            // Common AppBar for all roles
            appBar: AppBar(
              automaticallyImplyLeading: false,

              backgroundColor: Colors.white,

              elevation: 0,

              centerTitle: false,

              // Arrow logo
              title: Image.asset('assets/images/logo.png', height: 38),

              actions: [
                // ==============================
                // PUSH NOTIFICATION BELL
                // ==============================
                IgnorePointer(
                  ignoring: _busy,

                  child: EnquiryBell(key: ValueKey(user.uid), uid: user.uid),
                ),

                // ==============================
                // LOGOUT BUTTON
                // ==============================
                IconButton(
                  tooltip: 'Logout',

                  onPressed: _busy ? null : _logout,

                  icon: const Icon(Icons.logout, color: Colors.red),
                ),

                const SizedBox(width: 12),
              ],
            ),

            // Dashboard body
            body: SafeArea(
              child: Column(
                children: [
                  // Loading indicator
                  if (_busy)
                    const LinearProgressIndicator(color: AppTheme.primaryColor),

                  // Display errors
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(12),

                      child: Text(
                        _error!,

                        style: const TextStyle(color: Colors.red),
                      ),
                    ),

                  // ==============================
                  // ROLE-BASED DASHBOARD
                  // ==============================
                  Expanded(child: RoleRouter(key: ValueKey(user.uid))),
                ],
              ),
            ),
          );
        }

        // ======================================
        // LOGIN PAGE UI
        // ======================================

        return Scaffold(
          appBar: AppBar(),

          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Container(
                  constraints: const BoxConstraints(maxWidth: 440),

                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(24),

                    border: Border.all(color: const Color(0xFFE1E6D8)),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      // Arrow logo
                      Center(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 176,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Login form
                      _buildForm(),

                      // Loading indicator
                      if (_busy)
                        const LinearProgressIndicator(
                          color: AppTheme.primaryColor,
                        ),

                      // Error or success message
                      if (_error != null || _notice != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),

                          child: Text(
                            _error ?? _notice!,

                            textAlign: TextAlign.center,

                            style: TextStyle(
                              color: _error != null
                                  ? Colors.red
                                  : const Color(0xFF526B19),

                              fontSize: 14,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // LOGIN FORM
  // ==========================================

  Widget _buildForm() {
    return Form(
      key: _formKey,

      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            // ==================================
            // WELCOME HEADING
            // ==================================
            const Text(
              'Welcome back',

              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),

            const SizedBox(height: 22),

            // ==================================
            // EMAIL ADDRESS FIELD
            // ==================================
            TextFormField(
              key: _emailKey,

              controller: _email,

              enabled: !_busy,

              keyboardType: TextInputType.emailAddress,

              textInputAction: TextInputAction.next,

              autofillHints: const [AutofillHints.email],

              decoration: const InputDecoration(
                labelText: 'Email Address',

                prefixIcon: Icon(Icons.email_outlined),
              ),

              // Email validation
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email';
                }

                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(value.trim())) {
                  return 'Enter a valid email address';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            // ==================================
            // PASSWORD FIELD
            // ==================================
            TextFormField(
              controller: _password,

              enabled: !_busy,

              obscureText: _hidden,

              autocorrect: false,

              enableSuggestions: false,

              textInputAction: TextInputAction.done,

              autofillHints: const [AutofillHints.password],

              onFieldSubmitted: (value) {
                _login();
              },

              decoration: InputDecoration(
                labelText: 'Password',

                prefixIcon: const Icon(Icons.lock_outline),

                // Password visibility
                suffixIcon: IconButton(
                  tooltip: _hidden ? 'Show password' : 'Hide password',

                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),

                  onPressed: () {
                    setState(() {
                      _hidden = !_hidden;
                    });
                  },
                ),
              ),

              // Password validation
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }

                return null;
              },
            ),

            // ==================================
            // FORGOT PASSWORD BUTTON
            // ==================================
            Align(
              alignment: Alignment.centerRight,

              child: TextButton(
                onPressed: _busy ? null : _forgotPassword,

                child: const Text('Forgot password?'),
              ),
            ),

            const SizedBox(height: 16),

            // ==================================
            // LOGIN BUTTON
            // ==================================
            ElevatedButton(
              onPressed: _busy ? null : _login,

              child: const Text(
                'Login',

                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            // ==================================
            // CREATE ACCOUNT BUTTON
            // ==================================
            TextButton(
              onPressed: _busy
                  ? null
                  : () {
                      Navigator.pushReplacementNamed(context, '/register');
                    },

              child: const Text('Create Account'),
            ),
          ],
        ),
      ),
    );
  }
}
