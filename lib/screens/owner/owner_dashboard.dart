import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../common/enquiries_screen.dart';
import '../common/feedback_screen.dart';

import 'add_product_screen.dart';
import 'catalogue_report_screen.dart';
import 'manage_products_screen.dart';
import 'people_screen.dart';

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

typedef _Feed = Stream<QuerySnapshot<Map<String, dynamic>>>;

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final db = FirebaseFirestore.instance;

  // ==========================================
  // FIRESTORE STREAMS
  // ==========================================

  // Products

  late final products = db.collection('products').orderBy('name').snapshots();

  // Registered users

  late final users = db
      .collection('users')
      .orderBy('createdAt', descending: true)
      .snapshots();

  // Retailers

  late final staff = db
      .collection('staff')
      .where('role', isEqualTo: 'retailer')
      .snapshots();

  // Enquiries

  late final enquiries = db
      .collection('enquiries')
      .orderBy('createdAt', descending: true)
      .snapshots();

  // ==========================================
  // NAVIGATION
  // ==========================================

  void open(Widget page) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  // ==========================================
  // REUSABLE STREAM BUILDER
  // ==========================================

  Widget live(_Feed stream, Widget Function(List<_Doc>) render) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,

      builder: (context, snap) {
        if (snap.hasError) {
          return const Text('Unable to load data. Check owner access.');
        }

        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return render(snap.data!.docs);
      },
    );
  }

  // ==========================================
  // SECTION HEADINGS
  // ==========================================

  Widget heading(String title, [Widget? page]) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),

      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),

          if (page != null)
            TextButton(
              onPressed: () => open(page),

              child: const Text('View all'),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // QUICK ACTION BUTTON
  // ==========================================

  Widget action(String title, IconData icon, Widget page) {
    return ElevatedButton.icon(
      onPressed: () => open(page),

      icon: Icon(icon),

      label: Text(title),
    );
  }

  // ==========================================
  // DASHBOARD STATISTICS CARD
  // ==========================================

  Widget metric(
    String label,
    int value,
    IconData icon,
    Color color,
    Widget page,
  ) {
    return Card(
      color: Colors.white,

      margin: EdgeInsets.zero,

      child: InkWell(
        onTap: () => open(page),

        child: Padding(
          padding: const EdgeInsets.all(14),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Icon(icon, color: color),

              const SizedBox(height: 6),

              Text(
                '$value',

                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // MAIN OWNER DASHBOARD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    const inbox = EnquiriesScreen(inbox: Inbox.owner);

    const people = PeopleScreen();

    const shop = ManageProductsScreen();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),

        child: ListView(
          padding: const EdgeInsets.all(18),

          children: [
            // ==================================
            // OWNER WELCOME BANNER
            // ==================================
            Container(
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),

                gradient: const LinearGradient(
                  colors: [Color(0xFF304414), Color(0xFF637E29)],
                ),
              ),

              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'ARROW  /  OWNER',

                    style: TextStyle(color: Colors.white, letterSpacing: 2),
                  ),

                  SizedBox(height: 14),

                  // Dynamic owner name
                  OwnerName(
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 6),

                  Text(
                    'Manage your catalogue, people and enquiries.',

                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            // ==================================
            // QUICK ACTIONS
            // ==================================
            heading('Quick actions'),

            Wrap(
              spacing: 10,

              runSpacing: 10,

              children: [
                // Customer and retailer management
                action('Customers & retailers', Icons.people_outline, people),

                // Customer feedback and ratings
                action(
                  'Customer feedback',
                  Icons.star_outline,
                  const OwnerFeedbackScreen(),
                ),

                // Enquiry management
                action('Manage enquiries', Icons.inbox_outlined, inbox),

                // HTTP REST API catalogue report
                action(
                  'Catalogue report',
                  Icons.analytics_outlined,
                  const CatalogueReportScreen(),
                ),

                // Manage existing products
                action('Manage products', Icons.inventory_2_outlined, shop),

                // Add new product
                action(
                  'Add product',
                  Icons.add_box_outlined,
                  const AddProductScreen(),
                ),
              ],
            ),

            // ==================================
            // BUSINESS OVERVIEW
            // ==================================
            heading('Business overview'),

            LayoutBuilder(
              builder: (context, box) {
                // Responsive dashboard layout

                final columns = box.maxWidth >= 740
                    ? 3
                    : box.maxWidth >= 320
                    ? 2
                    : 1;

                final width = (box.maxWidth - 12 * (columns - 1)) / columns;

                Widget tile(Widget child) {
                  return SizedBox(width: width, child: child);
                }

                return Wrap(
                  spacing: 12,

                  runSpacing: 12,

                  children: [
                    // Total products
                    tile(
                      live(
                        products,

                        (d) => metric(
                          'Total products',
                          d.length,
                          Icons.inventory_2_outlined,
                          Colors.green,
                          shop,
                        ),
                      ),
                    ),

                    // Registered customers and staff
                    tile(
                      live(
                        users,

                        (d) => metric(
                          'Registered profiles',
                          d.length,
                          Icons.people_outline,
                          Colors.indigo,
                          people,
                        ),
                      ),
                    ),

                    // Total retailers
                    tile(
                      live(
                        staff,

                        (d) => metric(
                          'Retailers',
                          d.length,
                          Icons.storefront,
                          Colors.orange,
                          people,
                        ),
                      ),
                    ),

                    // Available products
                    tile(
                      live(
                        products,

                        (d) => metric(
                          'Available products',

                          d.where((p) => p['available'] == true).length,

                          Icons.check_circle_outline,
                          Colors.teal,
                          shop,
                        ),
                      ),
                    ),

                    // Total enquiries
                    tile(
                      live(
                        enquiries,

                        (d) => metric(
                          'Total enquiries',
                          d.length,
                          Icons.inbox_outlined,
                          Colors.deepPurple,
                          inbox,
                        ),
                      ),
                    ),

                    // Completed enquiries
                    tile(
                      live(
                        enquiries,

                        (d) => metric(
                          'Completed enquiries',

                          d.where((e) => e['status'] == 'Completed').length,

                          Icons.task_alt,
                          Colors.teal,
                          inbox,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            // ==================================
            // RECENT ENQUIRIES
            // ==================================
            heading('Recent enquiries', inbox),

            live(enquiries, (docs) {
              if (docs.isEmpty) {
                return const Text('No enquiries yet.');
              }

              return Column(
                children: [
                  for (final d in docs.take(5))
                    Card(
                      color: Colors.white,

                      child: ListTile(
                        onTap: () => open(inbox),

                        leading: const Icon(Icons.mail_outline),

                        title: Text(d['product']),

                        subtitle: Text(
                          "${d['email']}\n"
                          "${d['code']} · "
                          "Qty ${d['quantity']} · "
                          "${d['status']}",
                        ),

                        isThreeLine: true,
                      ),
                    ),
                ],
              );
            }),

            // ==================================
            // PRODUCT CATALOGUE
            // ==================================
            heading('Product catalogue', shop),

            live(products, (docs) {
              if (docs.isEmpty) {
                return const Text('No products yet.');
              }

              return SizedBox(
                height: 235,

                child: ListView(
                  scrollDirection: Axis.horizontal,

                  children: [
                    for (final p in docs.take(6))
                      SizedBox(
                        width: 200,

                        child: Card(
                          color: Colors.white,

                          child: InkWell(
                            onTap: () => open(shop),

                            child: Padding(
                              padding: const EdgeInsets.all(12),

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  // Product image
                                  Expanded(
                                    child: Center(
                                      child: Image.asset(
                                        p['image'],

                                        fit: BoxFit.contain,

                                        errorBuilder: (_, _, _) {
                                          return const Icon(
                                            Icons.image_not_supported_outlined,
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                                  // Product category
                                  Text(
                                    p['category'],

                                    maxLines: 1,

                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  // Product name
                                  Text(
                                    p['name'],

                                    maxLines: 2,

                                    overflow: TextOverflow.ellipsis,

                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  // Availability
                                  Text(
                                    p['available'] == true
                                        ? 'Available'
                                        : 'Unavailable',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),

            // ==================================
            // RECENT REGISTERED PROFILES
            // ==================================
            heading('Recent profiles', people),

            live(users, (docs) {
              if (docs.isEmpty) {
                return const Text('No registered profiles.');
              }

              return Column(
                children: [
                  for (final u in docs.take(5))
                    Card(
                      color: Colors.white,

                      child: ListTile(
                        onTap: () => open(people),

                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),

                        title: Text(u['name']),

                        subtitle: Text(u['email']),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
