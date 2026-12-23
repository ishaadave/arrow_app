import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'utils/app_theme.dart';

import 'screens/common/splash_screen.dart';
import 'screens/common/welcome_screen.dart';
import 'screens/common/guest_dashboard.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/registration_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ArrowApp());
}

class ArrowApp extends StatelessWidget {
  const ArrowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'Arrow',

      theme: AppTheme.lightTheme,

      home: const SplashScreen(),

      routes: {
        '/welcome': (context) => const WelcomeScreen(),

        '/login': (context) => const LoginScreen(),

        '/register': (context) => const RegistrationScreen(),

        '/guest': (context) => const GuestDashboard(),
      },
    );
  }
}
