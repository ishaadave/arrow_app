import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../utils/app_theme.dart';
import 'add_product_screen.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final ProductService productService = ProductService();

  final TextEditingController searchController = TextEditingController();

  late Stream<List<ProductModel>> productStream;

  String searchText = '';
  String selectedCategory = 'All';

  bool isImporting = false;

  @override
  void initState() {
    super.initState();

    productStream = productService.getProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Display success and error messages
  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : AppTheme.primaryColor,
      ),
    );
  }

  // Import brochure products
  Future<void> importProducts() async {
    if (isImporting) return;

    setState(() {
      isImporting = true;
    });

    try {
      final count = await productService.importProducts();

      if (count == 0) {
        showMessage('All brochure products already exist.');
      } else {
        showMessage('$count products imported successfully!');
      }
    } catch (e) {
      debugPrint(e.toString());

      showMessage(
        'Unable to import products. Check Firebase permissions.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isImporting = false;
        });
      }
    }
  }

  // Navigate to Add Product Screen
  void openAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddProductScreen()),
    );
  }

  // Delete Product
  Future<void> deleteProduct(ProductModel product) async {
    final confirm = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Product'),

          content: Text('Are you sure you want to delete ${product.name}?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(context, true);
              },

              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await productService.deleteProduct(product.id);

      showMessage('Product deleted successfully.');
    } catch (e) {
      showMessage('Unable to delete product.', error: true);
    }
  }

  // Update Product Availability
  Future<void> updateAvailability(ProductModel product, bool value) async {
    try {
      await productService.updateAvailability(product.id, value);

      showMessage('Availability updated successfully.');
    } catch (e) {
      showMessage('Unable to update availability.', error: true);
    }
  }

  // View Product Specifications
  void viewSpecification(ProductModel product) {
    showDialog(
      context: context,

      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,

          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850, maxHeight: 700),

            child: Column(
              children: [
                ListTile(
                  title: Text(
                    product.name,

                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  trailing: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    icon: const Icon(Icons.close),
                  ),
                ),

                const Divider(),

                Expanded(
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 5,

                    child: Center(
                      child: Image.asset(
                        product.specification,

                        fit: BoxFit.contain,

                        errorBuilder: (context, error, stack) {
                          return const Center(
                            child: Text('Specification unavailable'),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.all(15),

                  child: Text(
                    'Pinch or scroll to zoom',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Edit Product
  Future<void> editProduct(ProductModel product) async {
    final formKey = GlobalKey<FormState>();

    String name = product.name;
    String category = product.category;
    String description = product.description;
    String codes = product.codes.join(', ');

    final updated = await showDialog<ProductModel>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Edit Product',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: SizedBox(
            width: 450,

            child: SingleChildScrollView(
              child: Form(
                key: formKey,

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Image.asset(
                      product.image,
                      height: 130,
                      fit: BoxFit.contain,

                      errorBuilder: (context, error, stack) {
                        return const Icon(Icons.image_outlined, size: 60);
                      },
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      initialValue: product.name,

                      decoration: const InputDecoration(
                        labelText: 'Product Name',
                      ),

                      onSaved: (value) {
                        name = value!.trim();
                      },

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter product name';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      initialValue: product.category,

                      decoration: const InputDecoration(labelText: 'Category'),

                      onSaved: (value) {
                        category = value!.trim();
                      },

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter category';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      initialValue: product.description,

                      maxLines: 4,

                      decoration: const InputDecoration(
                        labelText: 'Description',
                        alignLabelWithHint: true,
                      ),

                      onSaved: (value) {
                        description = value?.trim() ?? '';
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      initialValue: product.codes.join(', '),

                      decoration: const InputDecoration(
                        labelText: 'Product Codes',
                        helperText: 'Separate codes with commas',
                      ),

                      onSaved: (value) {
                        codes = value?.trim() ?? '';
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                formKey.currentState!.save();

                final editedProduct = ProductModel(
                  id: product.id,

                  name: name,

                  category: category,

                  description: description,

                  codes: codes
                      .split(',')
                      .map((code) => code.trim())
                      .where((code) => code.isNotEmpty)
                      .toList(),

                  image: product.image,

                  specification: product.specification,

                  available: product.available,
                );

                Navigator.pop(context, editedProduct);
              },

              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    if (updated == null) return;

    try {
      await productService.updateProduct(updated);

      showMessage('Product updated successfully.');
    } catch (e) {
      showMessage('Unable to update product.', error: true);
    }
  }

  // Main Screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Add Product Button
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'manage_products_add_button',

        backgroundColor: AppTheme.primaryColor,

        foregroundColor: Colors.white,

        onPressed: openAddProduct,

        icon: const Icon(Icons.add),

        label: const Text(
          'Add Product',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      appBar: AppBar(
        title: const Text(
          'Manage Products',

          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: StreamBuilder<List<ProductModel>>(
          stream: productStream,

          builder: (context, snapshot) {
            // Error State
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 55,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 15),

                    const Text('Unable to load products.'),

                    const SizedBox(height: 15),

                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          productStream = productService.getProducts();
                        });
                      },

                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            // Loading State
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryColor),
              );
            }

            final products = snapshot.data!;

            // Categories
            final categories = [
              'All',

              ...products
                  .map((product) => product.category)
                  .where((category) => category.isNotEmpty && category != 'All')
                  .toSet(),
            ];

            final activeCategory = categories.contains(selectedCategory)
                ? selectedCategory
                : 'All';

            // Search and Filter
            final filteredProducts = products.where((product) {
              final matchesSearch =
                  product.name.toLowerCase().contains(searchText) ||
                  product.category.toLowerCase().contains(searchText) ||
                  product.codes.any(
                    (code) => code.toLowerCase().contains(searchText),
                  );

              final matchesCategory =
                  activeCategory == 'All' || product.category == activeCategory;

              return matchesSearch && matchesCategory;
            }).toList();

            final availableCount = products
                .where((product) => product.available)
                .length;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // Product Overview Banner
                        Container(
                          width: double.infinity,

                          padding: const EdgeInsets.all(22),

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),

                            gradient: const LinearGradient(
                              colors: [Color(0xFF405619), Color(0xFF78952B)],

                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              const Icon(
                                Icons.inventory_2_outlined,
                                color: Colors.white,
                                size: 40,
                              ),

                              const SizedBox(height: 12),

                              Text(
                                '${products.length} Products',

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                '$availableCount Available  •  '
                                '${products.length - availableCount} Unavailable',

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Import Products
                        ElevatedButton.icon(
                          onPressed: isImporting ? null : importProducts,

                          icon: const Icon(Icons.cloud_upload_outlined),

                          label: Text(
                            isImporting
                                ? 'Importing products...'
                                : 'Import Brochure Products',
                          ),
                        ),

                        if (isImporting)
                          const Padding(
                            padding: EdgeInsets.only(top: 10),

                            child: LinearProgressIndicator(),
                          ),

                        const SizedBox(height: 20),

                        // Search Bar
                        TextField(
                          controller: searchController,

                          decoration: InputDecoration(
                            hintText: 'Search products or codes',

                            prefixIcon: const Icon(Icons.search),

                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),

                              onPressed: () {
                                searchController.clear();

                                setState(() {
                                  searchText = '';
                                });
                              },
                            ),
                          ),

                          onChanged: (value) {
                            setState(() {
                              searchText = value.trim().toLowerCase();
                            });
                          },
                        ),

                        const SizedBox(height: 18),

                        // Category Filters
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,

                          child: Row(
                            children: categories.map((category) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 10),

                                child: ChoiceChip(
                                  label: Text(category),

                                  selected: activeCategory == category,

                                  selectedColor: const Color(0xFFDCE9B9),

                                  showCheckmark: false,

                                  onSelected: (value) {
                                    setState(() {
                                      selectedCategory = category;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Product Heading
                        Text(
                          'Products (${filteredProducts.length})',

                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Empty State
                if (filteredProducts.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(40),

                      child: Column(
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 65,
                            color: AppTheme.primaryColor,
                          ),

                          const SizedBox(height: 15),

                          Text(
                            products.isEmpty
                                ? 'Import the brochure to get started.'
                                : 'No matching products found.',

                            textAlign: TextAlign.center,

                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  // Products Grid
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),

                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 365,

                            mainAxisExtent: 440,

                            crossAxisSpacing: 18,

                            mainAxisSpacing: 18,
                          ),

                      delegate: SliverChildBuilderDelegate((context, index) {
                        return buildProductCard(filteredProducts[index]);
                      }, childCount: filteredProducts.length),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Reusable Product Card
  Widget buildProductCard(ProductModel product) {
    return Card(
      elevation: 1,

      margin: EdgeInsets.zero,

      color: Colors.white,

      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Product Image
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 165,

                color: const Color(0xFFF5F5F5),

                child: Image.asset(
                  product.image,

                  fit: BoxFit.contain,

                  errorBuilder: (context, error, stack) {
                    return const Icon(
                      Icons.image_not_supported_outlined,
                      size: 55,
                      color: Colors.grey,
                    );
                  },
                ),
              ),

              // Availability Badge
              Positioned(
                top: 10,
                right: 10,

                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),

                  decoration: BoxDecoration(
                    color: product.available
                        ? const Color(0xFF526B19)
                        : Colors.red,

                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    product.available ? 'Available' : 'Unavailable',

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Product Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // Category
                  Text(
                    product.category,

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Product Name
                  Text(
                    product.name,

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Description
                  Text(
                    product.description,

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),

                  const SizedBox(height: 6),

                  // Product Codes
                  Text(
                    product.codes.join(', '),

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Spacer(),

                  // Availability Switch
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Available',

                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),

                      Switch(
                        value: product.available,

                        activeThumbColor: AppTheme.primaryColor,

                        onChanged: (value) {
                          updateAvailability(product, value);
                        },
                      ),
                    ],
                  ),

                  const Divider(height: 1),

                  // Product Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,

                    children: [
                      // View Specifications
                      IconButton(
                        tooltip: 'Specifications',

                        onPressed: () {
                          viewSpecification(product);
                        },

                        icon: const Icon(
                          Icons.description_outlined,
                          color: AppTheme.primaryColor,
                        ),
                      ),

                      // Edit Product
                      IconButton(
                        tooltip: 'Edit Product',

                        onPressed: () {
                          editProduct(product);
                        },

                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                      ),

                      // Delete Product
                      IconButton(
                        tooltip: 'Delete Product',

                        onPressed: () {
                          deleteProduct(product);
                        },

                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
