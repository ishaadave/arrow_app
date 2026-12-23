import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../common/enquiries_screen.dart';
import 'owner_dashboard.dart';
import 'manage_products_screen.dart';
import 'add_product_screen.dart';
import 'people_screen.dart';

class OwnerNavigation extends StatefulWidget {
  const OwnerNavigation({super.key});

  @override
  State<OwnerNavigation> createState() => _OwnerNavigationState();
}

class _OwnerNavigationState extends State<OwnerNavigation> {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  int tab = 0;

  // Open a new screen

  void open(Widget page) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  // Reusable drawer item

  Widget drawerItem(String label, IconData icon, VoidCallback action) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        scaffoldKey.currentState?.closeDrawer();
        action();
      },
    );
  }

  // Bottom navigation selection

  void select(int index) {
    if (index == 4) {
      scaffoldKey.currentState?.openDrawer();
    } else {
      setState(() {
        tab = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      key: scaffoldKey,

      // Side navigation drawer
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Owner account details
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Color(0xFF405619)),

                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.admin_panel_settings,
                    color: Color(0xFF405619),
                  ),
                ),

                accountName: const OwnerName(
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                accountEmail: Text(email),
              ),

              // Dashboard
              drawerItem(
                'Dashboard',
                Icons.dashboard_outlined,
                () => select(0),
              ),

              // Manage products
              drawerItem(
                'Manage products',
                Icons.inventory_2_outlined,
                () => select(1),
              ),

              // Add product
              drawerItem(
                'Add product',
                Icons.add_box_outlined,
                () => open(const AddProductScreen()),
              ),

              // Customer and retailer management
              drawerItem(
                'Customers & retailers',
                Icons.people_outline,
                () => select(2),
              ),

              // Enquiry management
              drawerItem(
                'Manage enquiries',
                Icons.inbox_outlined,
                () => open(const EnquiriesScreen(inbox: Inbox.owner)),
              ),

              const Divider(),

              // Owner profile
              drawerItem('My profile', Icons.person_outline, () => select(3)),
            ],
          ),
        ),
      ),

      // Screen displayed according to selected tab
      body: switch (tab) {
        0 => const OwnerDashboard(),
        1 => const ManageProductsScreen(),
        2 => const PeopleScreen(),
        _ => profile(email),
      },

      // Bottom navigation bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,

        onTap: select,

        type: BottomNavigationBarType.fixed,

        selectedItemColor: const Color(0xFF526B19),

        selectedFontSize: 12,

        unselectedFontSize: 11,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Products',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            label: 'People',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),

          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Menu'),
        ],
      ),
    );
  }

  // Owner profile screen

  Widget profile(String email) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings,
                      size: 72,
                      color: Color(0xFF526B19),
                    ),

                    const SizedBox(height: 12),

                    // Dynamic owner name
                    const OwnerName(
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Divider(),

                    // Email
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email'),
                      subtitle: Text(email),
                    ),

                    // Account role
                    const ListTile(
                      leading: Icon(Icons.verified_user_outlined),
                      title: Text('Role'),
                      subtitle: Text('Owner'),
                    ),

                    // Company information
                    const ListTile(
                      leading: Icon(Icons.business),
                      title: Text('Omega Steel Products'),
                      subtitle: Text('Rajkot, Gujarat, India'),
                    ),

                    // People management button
                    ElevatedButton.icon(
                      onPressed: () => select(2),
                      icon: const Icon(Icons.manage_accounts_outlined),
                      label: const Text('Manage people'),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'To change your name, open Owners '
                      'and tap Edit my name.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
