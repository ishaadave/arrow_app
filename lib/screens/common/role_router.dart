import 'package:flutter/material.dart';

import '../../services/role_service.dart';

import '../owner/owner_navigation.dart';
import '../customer/customer_dashboard.dart';
import '../retailer/retailer_dashboard.dart';

class RoleRouter extends StatefulWidget {
  const RoleRouter({super.key});

  @override
  State<RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<RoleRouter> {
  final service = RoleService();

  late Stream<String> roleStream = service.watchUserRole();

  // Retry role loading

  void retry() {
    setState(() {
      roleStream = service.watchUserRole();
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String>(
      stream: roleStream,

      builder: (context, snapshot) {
        // Loading state

        if (snapshot.connectionState == ConnectionState.waiting ||
            snapshot.connectionState == ConnectionState.none) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                CircularProgressIndicator(color: Color(0xFF78952B)),

                SizedBox(height: 20),

                Text(
                  'Loading your dashboard...',
                  style: TextStyle(fontSize: 16, color: Color(0xFF526B19)),
                ),
              ],
            ),
          );
        }

        // Error handling

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),

                  const SizedBox(height: 16),

                  const Text(
                    'Unable to load your account',
                    textAlign: TextAlign.center,

                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Please check your internet connection '
                    'and account permissions.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    onPressed: retry,

                    icon: const Icon(Icons.refresh),

                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        // Role-based dashboard navigation

        final role = snapshot.data;

        switch (role) {
          case 'owner':
            return const OwnerNavigation();

          case 'retailer':
            return const RetailerDashboard();

          case 'customer':
            return const CustomerDashboard();

          default:
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  const Icon(Icons.person_off_outlined, size: 60),

                  const SizedBox(height: 15),

                  const Text('Unable to identify account role.'),

                  const SizedBox(height: 15),

                  ElevatedButton(onPressed: retry, child: const Text('Retry')),
                ],
              ),
            );
        }
      },
    );
  }
}
