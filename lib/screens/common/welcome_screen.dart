import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            // Desktop and Chrome layout

            if (isDesktop) {
              return Row(
                children: [
                  Expanded(flex: 6, child: buildKitchenImage()),

                  Expanded(
                    flex: 4,
                    child: Center(
                      child: SingleChildScrollView(
                        child: buildWelcomeContent(context),
                      ),
                    ),
                  ),
                ],
              );
            }

            // Mobile layout

            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 280, child: buildKitchenImage()),

                  buildWelcomeContent(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Kitchen background image

  Widget buildKitchenImage() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/hero.jpg', fit: BoxFit.cover),

        // Gradient overlay
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xB3000000)],
            ),
          ),
        ),

        // Brand tagline
        const Positioned(
          bottom: 35,
          left: 30,
          right: 30,
          child: Text(
            'A place for everything.\n'
            'A kitchen made for you.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  // Welcome screen content

  Widget buildWelcomeContent(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 460),

        padding: const EdgeInsets.all(32),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            // Arrow logo
            Image.asset('assets/images/logo.png', width: 220),

            const SizedBox(height: 45),

            // Welcome heading
            const Text(
              'Welcome to Arrow',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),

            const SizedBox(height: 12),

            // Description
            const Text(
              'Discover kitchen baskets, drawers and '
              'storage solutions for your home.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 35),

            // Login button
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },

                child: const Text(
                  'Login',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Create account button
            SizedBox(
              width: double.infinity,
              height: 50,

              child: OutlinedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/register');
                },

                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF526B19),

                  side: const BorderSide(color: AppTheme.primaryColor),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                child: const Text(
                  'Create Account',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Continue as guest button
            TextButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/guest');
              },

              icon: const Icon(Icons.arrow_forward),

              iconAlignment: IconAlignment.end,

              label: const Text(
                'Continue as Guest',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
