import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../utils/app_theme.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final formKey = GlobalKey<FormState>();

  final productService = ProductService();

  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();
  final codesController = TextEditingController();

  late Future<List<ProductModel>> brochureProducts;

  ProductModel? selectedProduct;

  bool available = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    brochureProducts = productService.loadLocalProducts();
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    codesController.dispose();

    super.dispose();
  }

  Future<void> saveProduct() async {
    if (isLoading || !formKey.currentState!.validate()) {
      return;
    }

    if (selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a product image')),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final product = ProductModel(
        id: '',

        name: nameController.text.trim(),

        category: categoryController.text.trim(),

        description: descriptionController.text.trim(),

        codes: codesController.text
            .split(',')
            .map((code) => code.trim())
            .where((code) => code.isNotEmpty)
            .toList(),

        image: selectedProduct!.image,

        specification: selectedProduct!.specification,

        available: available,
      );

      await productService.addProduct(product);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added successfully!'),
          backgroundColor: AppTheme.primaryColor,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to add product'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add New Product',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 650),

              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(22),

                border: Border.all(color: const Color(0xFFE5E8DD)),
              ),

              child: Form(
                key: formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    const Text(
                      'Product Information',

                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Image Preview
                    Container(
                      height: 220,

                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),

                        borderRadius: BorderRadius.circular(16),
                      ),

                      child: selectedProduct == null
                          ? const Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 70,
                              color: AppTheme.primaryColor,
                            )
                          : Image.asset(
                              selectedProduct!.image,
                              fit: BoxFit.contain,
                            ),
                    ),

                    const SizedBox(height: 20),

                    // Brochure Image Selection
                    FutureBuilder<List<ProductModel>>(
                      future: brochureProducts,

                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text('Unable to load brochure images');
                        }

                        if (!snapshot.hasData) {
                          return const LinearProgressIndicator();
                        }

                        final products = snapshot.data!;

                        return DropdownButtonFormField<ProductModel>(
                          isExpanded: true,

                          initialValue: selectedProduct,

                          decoration: const InputDecoration(
                            labelText: 'Image and specification',
                            prefixIcon: Icon(Icons.image_outlined),
                          ),

                          items: products.map((product) {
                            return DropdownMenuItem<ProductModel>(
                              value: product,

                              child: Text(
                                product.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),

                          onChanged: (product) {
                            if (product == null) return;

                            setState(() {
                              selectedProduct = product;

                              categoryController.text = product.category;
                            });
                          },

                          validator: (value) {
                            if (value == null) {
                              return 'Select a product image';
                            }

                            return null;
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: nameController,

                      decoration: const InputDecoration(
                        labelText: 'Product Name',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter product name';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: categoryController,

                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter category';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: descriptionController,

                      maxLines: 4,

                      decoration: const InputDecoration(
                        labelText: 'Product Description',
                        alignLabelWithHint: true,
                      ),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter description';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: codesController,

                      decoration: const InputDecoration(
                        labelText: 'Product Codes',
                        helperText: 'Example: AR-101, AR-102',
                        prefixIcon: Icon(Icons.qr_code),
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.replaceAll(',', '').trim().isEmpty) {
                          return 'Enter product codes';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,

                      title: const Text(
                        'Product Available',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),

                      value: available,

                      activeThumbColor: AppTheme.primaryColor,

                      onChanged: (value) {
                        setState(() {
                          available = value;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed: isLoading ? null : saveProduct,

                      icon: const Icon(Icons.save_outlined),

                      label: Text(isLoading ? 'Saving...' : 'Save Product'),
                    ),

                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 15),

                        child: LinearProgressIndicator(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
