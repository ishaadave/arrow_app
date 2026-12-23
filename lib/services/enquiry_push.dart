import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ==========================================
// FIREBASE PUSH NOTIFICATION SERVICE
// ==========================================

class EnquiryPush {
  // Firebase Web Push Public Key

  static const publicKey =
      'BKqEFtFPysJJ_TzMIDnUcIXnLicH9NiDzKWR9LMnqOw6H2LOMppsRnKf2dGU_JH9BDNA2YZaaEwLogSZNJ1FAQU';

  // Local storage

  static final prefs = SharedPreferencesAsync();

  static String key(String uid) {
    return 'arrow_push_$uid';
  }

  // Firestore device collection

  static CollectionReference<Map<String, dynamic>> devices(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('devices');
  }

  // ==========================================
  // REGISTER DEVICE IN FIRESTORE
  // ==========================================

  static Future<void> register(String uid, String fid) async {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      return;
    }

    final old = await prefs.getString(key(uid));

    final batch = FirebaseFirestore.instance.batch();

    // Remove previous registration if changed

    if (old != null && old != fid) {
      batch.delete(devices(uid).doc(old));
    }

    // Save installation ID

    batch.set(devices(uid).doc(fid), {
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit().timeout(const Duration(seconds: 15));

    // Save registration locally

    await prefs.setString(key(uid), fid);
  }

  // ==========================================
  // ENABLE PUSH NOTIFICATIONS
  // ==========================================

  static Future<void> enable(String uid) async {
    final fcm = FirebaseMessaging.instance;

    // Request notification permission

    final settings = await fcm.requestPermission();

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      throw Exception(
        'Allow notifications in your browser '
        'or device settings.',
      );
    }

    // Receive Firebase Installation ID

    final firstId = fcm.onRegistered.first.timeout(const Duration(seconds: 30));

    // Register current device

    await Future.wait<void>([
      fcm.register(vapidKey: kIsWeb ? publicKey : null),

      firstId.then((id) => register(uid, id)),
    ]);
  }

  // ==========================================
  // DISABLE PUSH NOTIFICATIONS
  // ==========================================

  static Future<void> disable(String uid) async {
    final fid = await prefs.getString(key(uid));

    if (fid == null) return;

    // Remove device from Firestore

    await devices(uid).doc(fid).delete().timeout(const Duration(seconds: 10));

    // Remove local registration

    await prefs.remove(key(uid));

    // Unregister Firebase Messaging

    await FirebaseMessaging.instance.unregister();
  }

  // ==========================================
  // CLEANUP BEFORE LOGOUT
  // ==========================================

  static Future<void> beforeLogout() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      await disable(user.uid);
    } catch (_) {
      try {
        await FirebaseMessaging.instance.unregister().timeout(
          const Duration(seconds: 5),
        );
      } catch (_) {
        debugPrint(
          'Unable to revoke notification registration '
          'while offline.',
        );
      }
    }
  }
}

// ==========================================
// NOTIFICATION BELL WIDGET
// ==========================================

class EnquiryBell extends StatefulWidget {
  final String uid;

  const EnquiryBell({super.key, required this.uid});

  @override
  State<EnquiryBell> createState() => _EnquiryBellState();
}

class _EnquiryBellState extends State<EnquiryBell> {
  StreamSubscription<RemoteMessage>? messages;

  StreamSubscription<String>? refresh;

  bool enabled = false;

  bool busy = true;

  @override
  void initState() {
    super.initState();

    start();
  }

  // ==========================================
  // DISPLAY NOTIFICATION MESSAGE
  // ==========================================

  void show(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // ==========================================
  // INITIALIZE NOTIFICATIONS
  // ==========================================

  Future<void> start() async {
    try {
      final uid = widget.uid;

      final saved = await EnquiryPush.prefs.getString(EnquiryPush.key(uid));

      if (!mounted) return;

      // Foreground notification listener

      messages = FirebaseMessaging.onMessage.listen((msg) {
        if (enabled && msg.data['kind'] == 'enquiry') {
          show(msg.notification?.body ?? 'Check your enquiries.');
        }
      });

      // Listen for registration changes

      refresh = FirebaseMessaging.instance.onRegistered.listen((fid) async {
        if (!enabled || busy) return;

        try {
          await EnquiryPush.register(uid, fid);
        } catch (_) {
          show('Please reconnect enquiry alerts.');
        }
      });

      // Restore previous notification preference

      if (saved != null) {
        await EnquiryPush.enable(uid);

        enabled = true;
      }
    } catch (_) {
      show('Tap the bell to reconnect alerts.');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  // ==========================================
  // ENABLE OR DISABLE NOTIFICATIONS
  // ==========================================

  Future<void> toggle() async {
    if (busy) return;

    setState(() {
      busy = true;
    });

    try {
      if (enabled) {
        await EnquiryPush.disable(widget.uid);
      } else {
        await EnquiryPush.enable(widget.uid);
      }

      enabled = !enabled;

      show(enabled ? 'Enquiry alerts enabled.' : 'Enquiry alerts disabled.');
    } catch (e) {
      show('Could not change alerts. $e');
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  // ==========================================
  // DISPOSE LISTENERS
  // ==========================================

  @override
  void dispose() {
    messages?.cancel();

    refresh?.cancel();

    super.dispose();
  }

  // ==========================================
  // NOTIFICATION BELL UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: enabled ? 'Disable enquiry alerts' : 'Enable enquiry alerts',

      onPressed: busy ? null : toggle,

      icon: Icon(
        enabled ? Icons.notifications_active : Icons.notifications_none,

        color: const Color(0xFF526B19),
      ),
    );
  }
}
