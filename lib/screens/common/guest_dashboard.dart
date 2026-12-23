import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../services/product_service.dart';

class GuestDashboard extends StatefulWidget {
  const GuestDashboard({super.key});

  @override
  State<GuestDashboard> createState() => _GuestDashboardState();
}

class _GuestDashboardState extends State<GuestDashboard> {
  final search = TextEditingController();

  final service = ProductService();

  late Stream<List<ProductModel>> products = service.getProducts();

  String? category;

  bool availableOnly = false;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  // Reset search and filters

  void reset() {
    setState(() {
      search.clear();
      category = null;
      availableOnly = false;
    });
  }

  // Login required dialog

  Future<void> account(String reason) async {
    final route = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Sign in to Arrow'),

        content: Text('Log in or create an account to $reason.'),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialog);
            },
            child: const Text('Keep browsing'),
          ),

          OutlinedButton(
            onPressed: () {
              Navigator.pop(dialog, '/register');
            },
            child: const Text('Create account'),
          ),

          FilledButton(
            onPressed: () {
              Navigator.pop(dialog, '/login');
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );

    if (mounted && route != null) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  // Product image with error handling

  Widget photo(String path) {
    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) {
        return const Center(child: Text('Image unavailable'));
      },
    );
  }

  // Product specification with zoom

  void specification(ProductModel p) {
    showDialog<void>(
      context: context,
      builder: (dialog) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Specifications'),

            leading: CloseButton(
              onPressed: () {
                Navigator.pop(dialog);
              },
            ),
          ),

          body: InteractiveViewer(
            minScale: 1,
            maxScale: 6,
            child: SizedBox.expand(child: photo(p.specification)),
          ),
        ),
      ),
    );
  }

  // Product details

  Future<void> details(ProductModel p) async {
    final reason = await showModalBottomSheet<String>(
      context: context,

      isScrollControlled: true,

      useSafeArea: true,

      showDragHandle: true,

      constraints: const BoxConstraints(maxWidth: 650),

      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,

          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),

          children: [
            // Product image
            SizedBox(height: 220, child: photo(p.image)),

            const SizedBox(height: 16),

            // Product category
            Text(p.category),

            // Product name
            Text(p.name, style: Theme.of(sheet).textTheme.headlineSmall),

            const SizedBox(height: 12),

            // Product description
            Text(p.description),

            // Product codes
            if (p.codes.isNotEmpty) ...[
              const SizedBox(height: 12),

              SelectableText('Product codes: ${p.codes.join(', ')}'),
            ],

            const SizedBox(height: 16),

            // Specification button
            OutlinedButton.icon(
              onPressed: p.specification.isEmpty
                  ? null
                  : () => specification(p),

              icon: const Icon(Icons.zoom_in),

              label: const Text('View specifications'),
            ),

            const SizedBox(height: 8),

            // Enquiry button
            ElevatedButton(
              onPressed: p.available
                  ? () => Navigator.pop(sheet, 'send an enquiry')
                  : null,

              child: Text(
                p.available ? 'Send enquiry' : 'Currently unavailable',
              ),
            ),

            // Favourite button
            TextButton.icon(
              onPressed: () {
                Navigator.pop(sheet, 'save favourites');
              },

              icon: const Icon(Icons.favorite_border),

              label: const Text('Save to favourites'),
            ),
          ],
        ),
      ),
    );

    if (mounted && reason != null) {
      await account(reason);
    }
  }

  // Individual product card

  Widget productCard(ProductModel p) {
    return Card(
      color: Colors.white,

      margin: EdgeInsets.zero,

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: () => details(p),

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // Product image
              Expanded(child: Center(child: photo(p.image))),

              const SizedBox(height: 8),

              // Category
              Text(p.category, maxLines: 1, overflow: TextOverflow.ellipsis),

              // Product name
              Text(
                p.name,

                maxLines: 2,

                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Availability and favourite button
              Row(
                children: [
                  Expanded(
                    child: Text(
                      p.available ? 'Available' : 'Unavailable',

                      style: TextStyle(
                        color: p.available
                            ? const Color(0xFF526B19)
                            : Colors.red.shade800,
                      ),
                    ),
                  ),

                  IconButton(
                    tooltip: 'Save to favourites',

                    onPressed: () {
                      account('save favourites');
                    },

                    icon: const Icon(Icons.favorite_border),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Product catalogue

  Widget catalogue(List<ProductModel> all) {
    // Get unique product categories

    final categories =
        all.map((p) => p.category).where((c) => c.isNotEmpty).toSet().toList()
          ..sort();

    final active = categories.contains(category) ? category : null;

    final query = search.text.trim().toLowerCase();

    // Search and filtering

    final results = all.where((p) {
      final matches = [
        p.name,
        p.category,
        ...p.codes,
      ].any((value) => value.toLowerCase().contains(query));

      return matches &&
          (active == null || active == p.category) &&
          (!availableOnly || p.available);
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // Welcome banner
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(24),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),

                  image: const DecorationImage(
                    image: AssetImage('assets/images/hero.jpg'),

                    fit: BoxFit.cover,

                    colorFilter: ColorFilter.mode(
                      Colors.black54,
                      BlendMode.darken,
                    ),
                  ),
                ),

                child: const Text(
                  'Explore Arrow\n'
                  'Kitchen storage & accessories',

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Search bar
              TextField(
                controller: search,

                onChanged: (_) {
                  setState(() {});
                },

                decoration: InputDecoration(
                  hintText: 'Search by name, category or code',

                  prefixIcon: const Icon(Icons.search),

                  suffixIcon: search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',

                          onPressed: () {
                            setState(() {
                              search.clear();
                            });
                          },

                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              // Category filters
              Wrap(
                spacing: 8,
                runSpacing: 4,

                children: [
                  // All category
                  ChoiceChip(
                    label: const Text('All'),

                    selected: active == null,

                    onSelected: (_) {
                      setState(() {
                        category = null;
                      });
                    },
                  ),

                  // Dynamic categories from Firestore
                  for (final c in categories)
                    ChoiceChip(
                      label: Text(c),

                      selected: active == c,

                      onSelected: (yes) {
                        setState(() {
                          category = yes ? c : null;
                        });
                      },
                    ),

                  // Availability filter
                  FilterChip(
                    label: const Text('Available only'),

                    selected: availableOnly,

                    onSelected: (yes) {
                      setState(() {
                        availableOnly = yes;
                      });
                    },
                  ),
                ],
              ),

              // Product count and reset button
              Row(
                children: [
                  Expanded(child: Text('Products (${results.length})')),

                  TextButton(
                    onPressed: reset,

                    child: const Text('Reset filters'),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Empty state
        if (results.isEmpty)
          SliverToBoxAdapter(
            child: Center(
              child: Text(
                all.isEmpty ? 'No products yet.' : 'No matching products.',
              ),
            ),
          )
        // Responsive product grid
        else
          SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 330,

              mainAxisExtent: 190 + MediaQuery.textScalerOf(context).scale(140),

              crossAxisSpacing: 12,

              mainAxisSpacing: 12,
            ),

            itemCount: results.length,

            itemBuilder: (_, i) {
              return productCard(results[i]);
            },
          ),
      ],
    );
  }

  // Main guest dashboard

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App bar
      appBar: AppBar(
        title: Image.asset('assets/images/logo.png', height: 34),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/login');
            },

            child: const Text('Login'),
          ),
        ],
      ),

      // Dashboard body
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),

            child: Padding(
              padding: const EdgeInsets.all(16),

              child: StreamBuilder<List<ProductModel>>(
                stream: products,

                builder: (context, snapshot) {
                  // Error handling

                  if (snapshot.hasError) {
                    return Center(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            products = service.getProducts();
                          });
                        },

                        child: const Text('Unable to load products. Retry'),
                      ),
                    );
                  }

                  // Loading indicator

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Display catalogue

                  return catalogue(snapshot.data!);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
