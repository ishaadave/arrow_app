import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/product_model.dart';
import '../../models/user_model.dart';
import '../../services/product_service.dart';
import '../../services/firestore_service.dart';

import '../common/enquiries_screen.dart';
import '../common/feedback_screen.dart';
import '../common/shopping.dart';

import 'edit_profile_screen.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  static const green = Color(0xFF526B19);

  static const email = 'info@omegasteel.in';

  final user = FirebaseAuth.instance.currentUser!;

  final prefs = SharedPreferencesAsync();

  final search = TextEditingController();

  final productService = ProductService();

  final profiles = FirestoreService();

  late Stream<List<ProductModel>> products = productService.getProducts();

  late Stream<UserModel?> profile = profiles.watchProfile();

  String get favKey => 'arrow_favourites_${user.uid}';

  Set<String> saved = {};

  bool ready = false;
  bool saving = false;
  bool failed = false;

  int tab = 0;

  String category = 'All';

  @override
  void initState() {
    super.initState();
    loadSaved();
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  // ==========================================
  // DISPLAY MESSAGE
  // ==========================================

  void message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  // ==========================================
  // LOAD FAVOURITES
  // ==========================================

  Future<void> loadSaved() async {
    try {
      final ids = await prefs.getStringList(favKey);

      if (!mounted) return;

      setState(() {
        saved = ids?.toSet() ?? {};
        ready = true;
        failed = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => failed = true);
      }
    }
  }

  // ==========================================
  // ADD OR REMOVE FAVOURITES
  // ==========================================

  Future<void> toggle(String id) async {
    if (!ready || saving) return;

    final next = {...saved};

    final removed = next.remove(id);

    if (!removed) {
      next.add(id);
    }

    setState(() => saving = true);

    try {
      await prefs.setStringList(favKey, next.toList());

      if (!mounted) return;

      setState(() => saved = next);

      message(removed ? 'Removed from favourites' : 'Added to favourites');
    } catch (_) {
      message('Could not save favourites.');
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  // ==========================================
  // BOTTOM NAVIGATION
  // ==========================================

  void select(int index) {
    setState(() {
      tab = index;
      category = 'All';
      search.clear();
    });
  }

  // ==========================================
  // EDIT CUSTOMER PROFILE
  // ==========================================

  Future<void> edit(UserModel p) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: p)),
    );

    if (ok == true) {
      message('Profile updated successfully!');
    }
  }

  // ==========================================
  // PRODUCT IMAGE
  // ==========================================

  Widget image(String path) {
    return Image.asset(
      path,
      fit: BoxFit.contain,

      errorBuilder: (_, _, _) {
        return const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 48,
            color: Colors.grey,
          ),
        );
      },
    );
  }

  // ==========================================
  // PRODUCT SPECIFICATIONS
  // ==========================================

  void specifications(ProductModel p) {
    showDialog<void>(
      context: context,

      builder: (ctx) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: Text(p.name),

            leading: CloseButton(onPressed: () => Navigator.pop(ctx)),
          ),

          body: Column(
            children: [
              Expanded(
                child: InteractiveViewer(
                  maxScale: 5,

                  child: SizedBox.expand(child: image(p.specification)),
                ),
              ),

              const SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(12),

                  child: Text('Pinch or scroll to zoom'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // EMAIL ENQUIRY
  // ==========================================

  Future<void> emailProduct(ProductModel p, String code, int qty) async {
    final subject = 'Product enquiry - ${p.name}';

    final body =
        'Dear Arrow Team,\n\n'
        'Please share pricing and availability '
        'for ${p.name}.\n'
        'Category: ${p.category}\n'
        'Code: $code\n'
        'Quantity: $qty\n'
        'Customer email: ${user.email ?? ""}\n\n'
        'Thank you.';

    final uri = Uri(
      scheme: 'mailto',

      path: email,

      query:
          'subject=${Uri.encodeComponent(subject)}'
          '&body=${Uri.encodeComponent(body)}',
    );

    try {
      if (await launchUrl(uri)) return;
    } catch (_) {
      // Show the copyable enquiry if email cannot open.
    }

    if (!mounted) return;

    final draft =
        'To: $email\n'
        'Subject: $subject\n\n'
        '$body';

    await showDialog<void>(
      context: context,

      builder: (ctx) => AlertDialog(
        title: const Text('Email enquiry'),

        content: SingleChildScrollView(child: SelectableText(draft)),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),

            child: const Text('Close'),
          ),

          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: draft));

              if (ctx.mounted) {
                Navigator.pop(ctx);
              }

              message('Enquiry copied.');
            },

            child: const Text('Copy enquiry'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PRODUCT DETAILS
  // ==========================================

  void details(ProductModel p) {
    final codes = p.codes.toSet();

    var code = codes.isEmpty ? 'Not specified' : codes.first;

    int qty = 1;

    showModalBottomSheet<void>(
      context: context,

      isScrollControlled: true,

      useSafeArea: true,

      showDragHandle: true,

      backgroundColor: Colors.white,

      constraints: const BoxConstraints(maxWidth: 750),

      builder: (_) => StatefulBuilder(
        builder: (ctx, update) {
          return SafeArea(
            child: ListView(
              shrinkWrap: true,

              padding: const EdgeInsets.all(20),

              children: [
                SizedBox(height: 220, child: image(p.image)),

                const SizedBox(height: 12),

                Text(
                  p.category,

                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Text(p.name, style: Theme.of(ctx).textTheme.headlineSmall),

                const SizedBox(height: 6),

                availability(p),

                const SizedBox(height: 16),

                Text(p.description),

                // Product codes
                if (codes.isNotEmpty) ...[
                  const SizedBox(height: 16),

                  const Text(
                    'Select product code',

                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 6),

                  Wrap(
                    spacing: 8,
                    runSpacing: 6,

                    children: [
                      for (final value in codes)
                        ChoiceChip(
                          label: Text(value),

                          selected: code == value,

                          onSelected: (_) {
                            update(() {
                              code = value;
                            });
                          },
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 12),

                // Product quantity
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Quantity',

                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),

                      onPressed: qty > 1 ? () => update(() => qty--) : null,
                    ),

                    Text(
                      '$qty',

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),

                      onPressed: qty < 999 ? () => update(() => qty++) : null,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Specifications
                OutlinedButton.icon(
                  onPressed: () => specifications(p),

                  icon: const Icon(Icons.zoom_in),

                  label: const Text('View Specifications'),
                ),

                const SizedBox(height: 12),

                // Shopping cart
                addToCart(ctx, p, code, qty),

                const SizedBox(height: 12),

                // Firebase enquiry submission
                SubmitEnquiryButton(product: p, code: code, quantity: qty),

                // Email enquiry
                ElevatedButton.icon(
                  onPressed: p.available
                      ? () => emailProduct(p, code, qty)
                      : null,

                  icon: const Icon(Icons.email_outlined),

                  label: const Text('Enquire by Email'),
                ),

                const SizedBox(height: 14),

                const Text(
                  'Add products to your cart to request a quotation '
                  'or submit an enquiry directly. '
                  'Track quotations and orders in Enquiries.',

                  textAlign: TextAlign.center,

                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),

                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // PRODUCT AVAILABILITY
  // ==========================================

  Widget availability(ProductModel p) {
    return Text(
      p.available ? 'Available' : 'Unavailable',

      style: TextStyle(
        color: p.available ? green : Colors.red.shade800,

        fontWeight: FontWeight.w600,
      ),
    );
  }

  // ==========================================
  // PRODUCT CARD
  // ==========================================

  Widget card(ProductModel p) {
    final liked = saved.contains(p.id);

    return Card(
      color: Colors.white,

      margin: EdgeInsets.zero,

      elevation: 1,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: () => details(p),

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,

                  children: [
                    image(p.image),

                    // Favourite button
                    Positioned(
                      right: 0,
                      top: 0,

                      child: IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                        ),

                        tooltip: liked
                            ? 'Remove from favourites'
                            : 'Add to favourites',

                        onPressed: ready && !saving ? () => toggle(p.id) : null,

                        icon: Icon(
                          liked ? Icons.favorite : Icons.favorite_border,

                          color: liked ? Colors.red : Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              Text(
                p.category,

                maxLines: 1,

                overflow: TextOverflow.ellipsis,

                style: const TextStyle(color: green, fontSize: 12),
              ),

              Text(
                p.name,

                maxLines: 2,

                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                p.description,

                maxLines: 2,

                overflow: TextOverflow.ellipsis,

                style: const TextStyle(fontSize: 12),
              ),

              availability(p),

              const SizedBox(height: 6),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 40),

                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),

                onPressed: () => details(p),

                child: const Text('View Details'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // HOME BANNER
  // ==========================================

  Widget banner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),

        image: const DecorationImage(
          image: AssetImage('assets/images/hero.jpg'),

          fit: BoxFit.cover,

          colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'ARROW KITCHEN BASKET & UTILITY',

            style: TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 12),

          const Text(
            'A place for everything.\n'
            'A kitchen made for you.',

            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          ElevatedButton.icon(
            onPressed: () => select(1),

            icon: const Icon(Icons.arrow_forward),

            label: const Text('Explore Collection'),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: green,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PRODUCT CATALOGUE
  // ==========================================

  Widget catalogue() {
    return StreamBuilder<List<ProductModel>>(
      stream: products,

      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  products = productService.getProducts();
                });
              },

              child: const Text('Could not load products. Retry'),
            ),
          );
        }

        if (!snap.hasData || (tab == 2 && !ready && !failed)) {
          return const Center(child: CircularProgressIndicator());
        }

        final all = snap.data!;

        // Generate categories
        final categories = {
          'All',

          for (final p in all)
            if (p.category.isNotEmpty) p.category,
        };

        final active = categories.contains(category) ? category : 'All';

        final query = search.text.trim().toLowerCase();

        // Search and filter products
        final list = all.where((p) {
          final match = [
            p.name,
            p.category,
            ...p.codes,
          ].any((s) => s.toLowerCase().contains(query));

          return match &&
              (active == 'All' || active == p.category) &&
              (tab != 2 || saved.contains(p.id));
        }).toList();

        return CustomScrollView(
          key: PageStorageKey('catalogue_$tab'),

          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  // Shopping cart
                  cartButton(context),

                  const SizedBox(height: 14),

                  // Home, products and favourites
                  if (tab == 0)
                    banner()
                  else ...[
                    Text(
                      tab == 1 ? 'Explore Products' : 'My Favourites',

                      style: Theme.of(context).textTheme.headlineSmall,
                    ),

                    Text(
                      tab == 1
                          ? 'Find the right storage for your kitchen.'
                          : 'Your saved Arrow products.',
                    ),
                  ],

                  if (failed)
                    TextButton(
                      onPressed: loadSaved,

                      child: const Text('Retry loading favourites'),
                    ),

                  const SizedBox(height: 16),

                  // Search bar
                  TextField(
                    controller: search,

                    onChanged: (_) {
                      setState(() {});
                    },

                    decoration: InputDecoration(
                      hintText: 'Search products or codes...',

                      prefixIcon: const Icon(Icons.search),

                      suffixIcon: search.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                setState(() {
                                  search.clear();
                                });
                              },

                              icon: const Icon(Icons.clear),
                            ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'Categories',

                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 6),

                  // Category filters
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,

                    children: [
                      for (final c in categories)
                        ChoiceChip(
                          label: Text(c),

                          selected: c == active,

                          onSelected: (_) {
                            setState(() {
                              category = c;
                            });
                          },
                        ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),

                    child: Text(
                      "${tab == 2 ? 'Saved Products' : 'Our Collection'} "
                      "(${list.length})",

                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),

            // Empty product list
            if (list.isEmpty)
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 24),

                    const Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.grey,
                      size: 60,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      tab == 2 && saved.isEmpty
                          ? 'No favourites yet'
                          : 'No matching products found',
                    ),

                    TextButton(
                      onPressed: () => select(1),

                      child: const Text('Explore Products'),
                    ),
                  ],
                ),
              )
            // Product grid
            else
              SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 320,

                  mainAxisExtent:
                      220 + MediaQuery.textScalerOf(context).scale(175),

                  mainAxisSpacing: 14,

                  crossAxisSpacing: 14,
                ),

                itemCount: list.length,

                itemBuilder: (_, i) {
                  return card(list[i]);
                },
              ),
          ],
        );
      },
    );
  }

  // ==========================================
  // CUSTOMER PROFILE
  // ==========================================

  Widget profilePage() {
    return StreamBuilder<UserModel?>(
      stream: profile,

      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  profile = profiles.watchProfile();
                });
              },

              child: const Text('Retry loading profile'),
            ),
          );
        }

        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final p = snap.data;

        if (p == null) {
          return Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/register');
              },

              child: const Text('Complete Profile'),
            ),
          );
        }

        final name = p.name.trim();

        return ListView(
          children: [
            // Profile header
            Container(
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),

                gradient: const LinearGradient(
                  colors: [Color(0xFF405619), Color(0xFF78952B)],
                ),
              ),

              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,

                    backgroundColor: Colors.white,

                    child: Text(
                      name.isEmpty ? 'A' : name.characters.first.toUpperCase(),

                      style: const TextStyle(fontSize: 30, color: green),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    name,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(p.email, style: const TextStyle(color: Colors.white)),

                  const SizedBox(height: 8),

                  const Chip(label: Text('Customer Account')),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Personal information
            Card(
              color: Colors.white,

              child: Column(
                children: [
                  ListTile(
                    title: const Text(
                      'Personal Information',

                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    trailing: IconButton(
                      onPressed: () => edit(p),

                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ),

                  ListTile(
                    leading: const Icon(Icons.person_outline),

                    title: const Text('Full Name'),

                    subtitle: Text(p.name),
                  ),

                  ListTile(
                    leading: const Icon(Icons.email_outlined),

                    title: const Text('Email Address'),

                    subtitle: Text(p.email),
                  ),

                  ListTile(
                    leading: const Icon(Icons.phone_outlined),

                    title: const Text('Mobile Number'),

                    subtitle: Text(p.phone.isEmpty ? 'Not provided' : p.phone),
                  ),

                  ElevatedButton(
                    onPressed: () => edit(p),

                    child: const Text('Edit Profile'),
                  ),

                  const SizedBox(height: 14),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Customer activities
            Card(
              color: Colors.white,

              child: Column(
                children: [
                  // Shopping cart
                  ListTile(
                    leading: const Icon(
                      Icons.shopping_cart_outlined,
                      color: green,
                    ),

                    title: const Text('My Shopping Cart'),

                    subtitle: const Text(
                      'Manage products and request quotations',
                    ),

                    trailing: const Icon(Icons.chevron_right),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const CartScreen(),
                        ),
                      );
                    },
                  ),

                  const Divider(height: 1),

                  // Enquiries and orders
                  ListTile(
                    leading: const Icon(
                      Icons.local_shipping_outlined,
                      color: green,
                    ),

                    title: const Text('My Enquiries & Orders'),

                    subtitle: const Text('View quotations and track orders'),

                    trailing: const Icon(Icons.chevron_right),

                    onTap: () => select(3),
                  ),

                  const Divider(height: 1),

                  // Favourites
                  ListTile(
                    leading: const Icon(Icons.favorite, color: Colors.red),

                    title: const Text('My Favourites'),

                    subtitle: Text('${saved.length} saved products'),

                    trailing: const Icon(Icons.chevron_right),

                    onTap: () => select(2),
                  ),

                  const Divider(height: 1),

                  // Feedback
                  ListTile(
                    leading: const Icon(Icons.star_outline, color: green),

                    title: const Text('Feedback and Ratings'),

                    subtitle: const Text('Rate your experience with Arrow'),

                    trailing: const Icon(Icons.chevron_right),

                    onTap: () {
                      Navigator.push(
                        context,

                        MaterialPageRoute<void>(
                          builder: (_) => const FeedbackScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Business information
            const Card(
              color: Colors.white,

              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      'Business & Support',

                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                  ListTile(
                    leading: Icon(Icons.business_outlined),

                    title: Text('Omega Steel Products'),

                    subtitle: Text('Arrow Kitchen Basket & Utility'),
                  ),

                  ListTile(
                    leading: Icon(Icons.location_on_outlined),

                    title: Text('Location'),

                    subtitle: Text('Rajkot, Gujarat, India'),
                  ),

                  ListTile(
                    leading: Icon(Icons.support_agent),

                    title: Text('Customer Support'),

                    subtitle: SelectableText(email),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  // ==========================================
  // MAIN CUSTOMER DASHBOARD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F9F5),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,

        onTap: select,

        type: BottomNavigationBarType.fixed,

        selectedItemColor: green,

        unselectedItemColor: Colors.grey.shade700,

        selectedFontSize: 12,

        unselectedFontSize: 11,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            activeIcon: Icon(Icons.grid_view_rounded),
            label: 'Products',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favourites',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.inbox_outlined),
            activeIcon: Icon(Icons.inbox),
            label: 'Enquiries',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),

      body: SafeArea(
        child: tab == 3
            ? const EnquiriesScreen(inbox: Inbox.customer)
            : Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: tab == 4 ? 650 : 1250),

                  child: Padding(
                    padding: const EdgeInsets.all(16),

                    child: tab == 4 ? profilePage() : catalogue(),
                  ),
                ),
              ),
      ),
    );
  }
}
