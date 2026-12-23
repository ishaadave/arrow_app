import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../services/product_api_service.dart';

class CatalogueReportScreen extends StatefulWidget {
  const CatalogueReportScreen({super.key});

  @override
  State<CatalogueReportScreen> createState() => _CatalogueReportScreenState();
}

class _CatalogueReportScreenState extends State<CatalogueReportScreen> {
  // API service

  final api = ProductApiService();

  // Category controller

  final category = TextEditingController(text: 'Flat Line');

  // Selected category filter

  String? filter;

  // Initially fetch all products using GET

  late Future<List<ProductModel>> result = api.allProducts();

  @override
  void dispose() {
    category.dispose();
    super.dispose();
  }

  // ==========================================
  // LOAD PRODUCTS USING REST API
  // ==========================================

  void load(String? value) {
    // Input validation

    if (value != null && value.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a category first.')));

      return;
    }

    setState(() {
      filter = value;

      // GET request for all products
      // POST request for category filtering

      result = value == null ? api.allProducts() : api.byCategory(value);
    });
  }

  // ==========================================
  // MAIN REPORT SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue report')),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),

            // ==================================
            // FUTURE BUILDER
            // ==================================
            child: FutureBuilder<List<ProductModel>>(
              future: result,

              builder: (context, snap) {
                // Check loading status

                final busy = snap.connectionState != ConnectionState.done;

                // Get product data

                final items = snap.data ?? <ProductModel>[];

                // Calculate available products

                final available = items.where((p) => p.available).length;

                return ListView(
                  padding: const EdgeInsets.all(18),

                  children: [
                    // ==================================
                    // CATEGORY INPUT FIELD
                    // ==================================
                    TextField(
                      controller: category,

                      decoration: const InputDecoration(
                        labelText: 'Exact category name',

                        prefixIcon: Icon(Icons.category_outlined),
                      ),

                      onSubmitted: busy ? null : (v) => load(v.trim()),
                    ),

                    const SizedBox(height: 12),

                    // ==================================
                    // API REQUEST BUTTONS
                    // ==================================
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,

                      children: [
                        // GET API Button
                        ElevatedButton(
                          onPressed: busy ? null : () => load(null),

                          child: const Text('All products'),
                        ),

                        // POST API Button
                        OutlinedButton(
                          onPressed: busy
                              ? null
                              : () {
                                  load(category.text.trim());
                                },

                          child: const Text('Filter by category'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ==================================
                    // LOADING STATE
                    // ==================================
                    if (busy)
                      const LinearProgressIndicator()
                    // ==================================
                    // ERROR HANDLING
                    // ==================================
                    else if (snap.hasError) ...[
                      Text(
                        'Could not load the report. '
                        '${snap.error}',
                      ),

                      TextButton(
                        onPressed: () {
                          load(filter);
                        },

                        child: const Text('Retry'),
                      ),
                    ]
                    // ==================================
                    // SUCCESSFUL API RESPONSE
                    // ==================================
                    else ...[
                      // Product statistics card
                      Card(
                        color: const Color(0xFF405619),

                        child: Padding(
                          padding: const EdgeInsets.all(18),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              // Report heading
                              Text(
                                filter == null ? 'All products' : filter!,

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                ),
                              ),

                              // Total, available and
                              // unavailable products
                              Text(
                                'Total: ${items.length}   '
                                'Available: $available   '
                                'Unavailable: '
                                '${items.length - available}',

                                style: const TextStyle(color: Colors.white),
                              ),

                              const SizedBox(height: 8),

                              // HTTP response status
                              Text(
                                filter == null
                                    ? 'GET • HTTP 200'
                                    : 'POST • HTTP 200',

                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Empty result
                      if (items.isEmpty)
                        const Text(
                          'No matches. Check spelling '
                          'and capital letters.',
                        ),

                      // ==================================
                      // PRODUCT REPORT LIST
                      // ==================================
                      for (final p in items)
                        Card(
                          child: ListTile(
                            // Product image
                            leading: Image.asset(
                              p.image,

                              width: 52,

                              height: 52,

                              errorBuilder: (_, _, _) {
                                return const Icon(Icons.inventory_2_outlined);
                              },
                            ),

                            // Product name
                            title: Text(p.name),

                            // Category and product codes
                            subtitle: Text(
                              '${p.category}\n'
                              '${p.codes.join(", ")}',
                            ),

                            // Availability indicator
                            trailing: Icon(
                              p.available ? Icons.check_circle : Icons.cancel,

                              color: p.available ? Colors.green : Colors.red,

                              semanticLabel: p.available
                                  ? 'Available'
                                  : 'Unavailable',
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
