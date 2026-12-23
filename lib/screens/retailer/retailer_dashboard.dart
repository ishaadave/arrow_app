import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../models/user_model.dart';

import '../../services/enquiry_service.dart';
import '../../services/firestore_service.dart';
import '../../services/product_service.dart';

import '../common/enquiries_screen.dart' show EnquiriesScreen;
import '../customer/edit_profile_screen.dart';

class RetailerDashboard extends StatefulWidget {
  const RetailerDashboard({super.key});

  @override
  State<RetailerDashboard> createState() => _RetailerDashboardState();
}

class _RetailerDashboardState extends State<RetailerDashboard> {
  static const green = Color(0xFF405619);

  final enquiries = EnquiryService();

  final products = ProductService();

  final profiles = FirestoreService();

  // Firestore Streams
  late Stream<List<Ticket>> orders = enquiries.watch(Inbox.retailer);

  late Stream<List<ProductModel>> catalogue = products.getProducts();

  late Stream<UserModel?> account = profiles.watchProfile();

  // State Variables
  int tab = 0;

  String search = '';

  bool availableOnly = false;

  // Main Dashboard
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: switch (tab) {
          0 => overview(),

          1 => const EnquiriesScreen(inbox: Inbox.retailer),

          2 => productList(),

          _ => profile(),
        },
      ),

      // Bottom App Bar
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,

        padding: EdgeInsets.zero,

        height: 72,

        child: Row(
          children: [
            destination(0, Icons.dashboard_outlined, 'Home'),

            destination(1, Icons.inbox_outlined, 'Enquiries'),

            destination(2, Icons.inventory_2_outlined, 'Products'),

            destination(3, Icons.person_outline, 'Profile'),
          ],
        ),
      ),
    );
  }

  // Bottom Navigation Item
  Widget destination(int index, IconData icon, String label) {
    final active = tab == index;

    final color = active ? green : Colors.black54;

    return Expanded(
      child: Semantics(
        selected: active,

        button: true,

        child: InkWell(
          onTap: () {
            setState(() {
              tab = index;
            });
          },

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),

                decoration: BoxDecoration(
                  color: active ? const Color(0xFFEAF0DB) : Colors.transparent,

                  borderRadius: BorderRadius.circular(18),
                ),

                child: Icon(icon, color: color),
              ),

              Text(
                label,

                maxLines: 1,

                overflow: TextOverflow.ellipsis,

                style: TextStyle(color: color, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Retry Widget
  Widget retry(String label, VoidCallback action) {
    return Center(
      child: TextButton.icon(
        icon: const Icon(Icons.refresh),

        onPressed: action,

        label: Text('Could not load $label. Retry'),
      ),
    );
  }

  // ==========================================
  // RETAILER HOME DASHBOARD
  // ==========================================

  Widget overview() {
    return StreamBuilder<List<Ticket>>(
      stream: orders,

      builder: (context, snap) {
        // Error Handling
        if (snap.hasError) {
          return retry(
            'enquiries',

            () => setState(() {
              orders = enquiries.watch(Inbox.retailer);
            }),
          );
        }

        // Loading
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final all = snap.data!;

        final open = all.where((d) => d['status'] != 'Completed').toList();

        final assigned = open.where((d) => d['status'] == 'Assigned').length;

        final working = open.where((d) => d['status'] == 'In progress').length;

        final completed = all.length - open.length;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),

            child: ListView(
              padding: const EdgeInsets.all(18),

              children: [
                // Welcome Banner
                Container(
                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),

                    gradient: const LinearGradient(
                      colors: [Color(0xFF283919), green],
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'ARROW  /  RETAILER',

                        style: TextStyle(
                          color: Color(0xFFD7EC89),
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        open.isEmpty
                            ? 'All caught up'
                            : 'Open enquiries: ${open.length}',

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: green,
                        ),

                        onPressed: () {
                          setState(() {
                            tab = 1;
                          });
                        },

                        icon: const Icon(Icons.inbox_outlined),

                        label: const Text('View enquiries'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Live Statistics
                LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth >= 700
                        ? 4
                        : box.maxWidth >= 290
                        ? 2
                        : 1;

                    final width = (box.maxWidth - 12 * (columns - 1)) / columns;

                    Widget stat(String label, int count, Color color) {
                      return Container(
                        width: width,

                        padding: const EdgeInsets.all(16),

                        decoration: BoxDecoration(
                          color: Colors.white,

                          borderRadius: BorderRadius.circular(16),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              '$count',

                              style: TextStyle(
                                color: color,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(label),
                          ],
                        ),
                      );
                    }

                    return Wrap(
                      spacing: 12,

                      runSpacing: 12,

                      children: [
                        stat('Total', all.length, green),

                        stat('Assigned', assigned, Colors.indigo),

                        stat('In progress', working, Colors.orange.shade900),

                        stat('Completed', completed, Colors.teal.shade800),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Recent Enquiries
                Text(
                  'Latest open enquiries',

                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 10),

                if (open.isEmpty)
                  const Text('No enquiries need your attention.'),

                for (final d in open.take(5))
                  Card(
                    color: Colors.white,

                    child: ListTile(
                      leading: const Icon(Icons.mail_outline, color: green),

                      title: Text(d['product']),

                      subtitle: Text(
                        "${d['code']} · Qty ${d['quantity']}"
                        "\n${d['status']}",
                      ),

                      isThreeLine: true,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // RETAILER PRODUCT CATALOGUE
  // ==========================================

  Widget productList() {
    return StreamBuilder<List<ProductModel>>(
      stream: catalogue,

      builder: (context, snap) {
        if (snap.hasError) {
          return retry(
            'products',

            () => setState(() {
              catalogue = products.getProducts();
            }),
          );
        }

        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Product Filtering
        final list = snap.data!.where((p) {
          final text = [p.name, p.category, ...p.codes].join(' ').toLowerCase();

          return (!availableOnly || p.available) &&
              text.contains(search.trim().toLowerCase());
        }).toList();

        return Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),

              child: TextFormField(
                initialValue: search,

                onChanged: (v) {
                  setState(() {
                    search = v;
                  });
                },

                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),

                  hintText: 'Name, category or code',
                ),
              ),
            ),

            // Availability Checkbox
            CheckboxListTile(
              value: availableOnly,

              onChanged: (v) {
                setState(() {
                  availableOnly = v ?? false;
                });
              },

              title: Text('Available only · ${list.length} results'),
            ),

            // Product List
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('No matching products.'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),

                      itemCount: list.length,

                      itemBuilder: (context, i) {
                        final p = list[i];

                        return Card(
                          color: Colors.white,

                          child: ListTile(
                            leading: photo(p, 56),

                            title: Text(p.name),

                            subtitle: Text(
                              "${p.category} · "
                              "${p.available ? 'Available' : 'Unavailable'}",
                            ),

                            trailing: const Icon(Icons.chevron_right),

                            onTap: () {
                              showProduct(p);
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // PRODUCT IMAGE WITH HERO ANIMATION
  // ==========================================

  Widget photo(ProductModel p, double size) {
    return Hero(
      tag: 'retailer-${p.id}',

      child: Image.asset(
        p.image,

        width: size,

        height: size,

        fit: BoxFit.contain,

        errorBuilder: (_, _, _) {
          return const Icon(Icons.broken_image_outlined);
        },
      ),
    );
  }

  // ==========================================
  // PRODUCT DETAILS SCREEN
  // ==========================================

  void showProduct(ProductModel p) {
    Navigator.push(
      context,

      MaterialPageRoute<void>(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: Text(p.name)),

          body: ListView(
            padding: const EdgeInsets.all(20),

            children: [
              // Animated Product Image
              Center(child: photo(p, 230)),

              // Category
              Text(p.category, style: const TextStyle(color: green)),

              // Product Name
              Text(p.name, style: Theme.of(ctx).textTheme.headlineSmall),

              const SizedBox(height: 12),

              // Product Description
              Text(p.description),

              const SizedBox(height: 12),

              // Product Codes
              Wrap(
                spacing: 8,

                children: [for (final code in p.codes) Chip(label: Text(code))],
              ),

              const SizedBox(height: 16),

              // Specifications
              const Text('Specifications · Pinch or scroll to zoom'),

              SizedBox(
                height: 380,

                child: InteractiveViewer(
                  maxScale: 6,

                  child: Image.asset(
                    p.specification,

                    fit: BoxFit.contain,

                    errorBuilder: (_, _, _) {
                      return const Center(
                        child: Text('Specification unavailable'),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // RETAILER PROFILE
  // ==========================================

  Widget profile() {
    return StreamBuilder<UserModel?>(
      stream: account,

      builder: (context, snap) {
        if (snap.hasError) {
          return retry(
            'profile',

            () => setState(() {
              account = profiles.watchProfile();
            }),
          );
        }

        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final p = snap.data;

        // Complete Missing Profile
        if (p == null) {
          return Center(
            child: FilledButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/register');
              },

              child: const Text('Complete profile'),
            ),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),

            child: ListView(
              shrinkWrap: true,

              padding: const EdgeInsets.all(22),

              children: [
                const Icon(Icons.storefront, color: green, size: 64),

                const SizedBox(height: 12),

                // Retailer Name
                Text(
                  p.name,

                  textAlign: TextAlign.center,

                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                const Text('Retailer account', textAlign: TextAlign.center),

                const SizedBox(height: 18),

                // Email
                ListTile(
                  leading: const Icon(Icons.email_outlined),

                  title: Text(p.email),
                ),

                // Phone
                ListTile(
                  leading: const Icon(Icons.phone_outlined),

                  title: Text(p.phone.isEmpty ? 'No phone saved' : p.phone),
                ),

                // Edit Profile
                ElevatedButton.icon(
                  icon: const Icon(Icons.edit_outlined),

                  label: const Text('Edit profile'),

                  onPressed: () async {
                    final saved = await Navigator.push<bool>(
                      context,

                      MaterialPageRoute<bool>(
                        builder: (_) => EditProfileScreen(profile: p),
                      ),
                    );

                    if (context.mounted && saved == true) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile updated.')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
