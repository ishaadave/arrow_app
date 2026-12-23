import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/user_model.dart';
import '../../services/firestore_service.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel profile;

  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();

  final _store = FirestoreService();

  // Existing customer details
  late final _name = TextEditingController(text: widget.profile.name);

  late final _phone = TextEditingController(text: widget.profile.phone);

  bool _saving = false;

  String? _error;

  @override
  void dispose() {
    _name.dispose();

    _phone.dispose();

    super.dispose();
  }

  // Save updated profile
  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) {
      return;
    }

    // Verify current user
    if (FirebaseAuth.instance.currentUser?.uid != widget.profile.uid) {
      setState(() {
        _error = 'Your account changed. Reopen your profile.';
      });

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await _store.updateProfile(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context, true);
      }
    } on FirebaseException catch (e) {
      if (!mounted) return;

      setState(() {
        _saving = false;

        _error = switch (e.code) {
          'permission-denied' =>
            'You do not have permission to edit this profile.',

          'not-found' => 'Profile missing. Go back and complete your profile.',

          _ => 'Could not save. Check your connection and try again.',
        };
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _saving = false;

        _error = 'Could not save your changes. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: !_saving,

      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Edit Profile',

            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),

        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),

              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),

                padding: const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(22),

                  border: Border.all(color: const Color(0xFFE5E8DD)),
                ),

                child: Form(
                  key: _form,

                  autovalidateMode: AutovalidateMode.onUserInteraction,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      // Profile Icon
                      const Center(
                        child: CircleAvatar(
                          radius: 45,

                          backgroundColor: Color(0xFFEAF0DB),

                          child: Icon(
                            Icons.person_outline,
                            size: 50,
                            color: Color(0xFF78952B),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Heading
                      const Text(
                        'Personal Information',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF292929),
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Keep your contact details up to date.',

                        textAlign: TextAlign.center,

                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),

                      const SizedBox(height: 30),

                      // Full Name
                      TextFormField(
                        controller: _name,

                        enabled: !_saving,

                        textCapitalization: TextCapitalization.words,

                        textInputAction: TextInputAction.next,

                        decoration: const InputDecoration(
                          labelText: 'Full Name',

                          prefixIcon: Icon(Icons.person_outline),
                        ),

                        validator: (value) {
                          final name = value?.trim() ?? '';

                          if (name.isEmpty) {
                            return 'Please enter your name';
                          }

                          if (name.length > 100) {
                            return 'Use at most 100 characters';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      // Email Address
                      TextFormField(
                        initialValue: widget.profile.email,

                        readOnly: true,

                        decoration: const InputDecoration(
                          labelText: 'Email Address',

                          prefixIcon: Icon(Icons.email_outlined),

                          suffixIcon: Icon(Icons.lock_outline),

                          helperText: 'Your registered email address',
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Mobile Number
                      TextFormField(
                        controller: _phone,

                        enabled: !_saving,

                        keyboardType: TextInputType.phone,

                        textInputAction: TextInputAction.done,

                        onFieldSubmitted: (_) => _save(),

                        decoration: const InputDecoration(
                          labelText: 'Mobile Number (Optional)',

                          prefixIcon: Icon(Icons.phone_outlined),

                          helperText: 'Enter 10 digits or leave blank.',
                        ),

                        validator: (value) {
                          final phone = value?.trim() ?? '';

                          if (phone.isEmpty) {
                            return null;
                          }

                          if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
                            return 'Enter exactly 10 digits';
                          }

                          return null;
                        },
                      ),

                      // Error Message
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),

                          child: Semantics(
                            liveRegion: true,

                            child: Text(
                              _error!,

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 28),

                      // Save Button
                      ElevatedButton.icon(
                        onPressed: _saving ? null : _save,

                        icon: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,

                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),

                        label: Text(
                          _saving ? 'Saving...' : 'Save Changes',

                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Cancel Button
                      SizedBox(
                        height: 50,

                        child: OutlinedButton.icon(
                          onPressed: _saving
                              ? null
                              : () {
                                  Navigator.pop(context, false);
                                },

                          icon: const Icon(Icons.close),

                          label: const Text(
                            'Cancel',

                            style: TextStyle(fontSize: 16),
                          ),

                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF526B19),

                            side: const BorderSide(color: Color(0xFF78952B)),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
