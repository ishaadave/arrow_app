import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get products {
    return _db.collection('products');
  }

  // Load original brochure products
  Future<List<ProductModel>> loadLocalProducts() async {
    final data = await rootBundle.loadString('assets/products/products.json');

    final List<dynamic> list = jsonDecode(data);

    return list.map((item) => ProductModel.fromJson(item)).toList();
  }

  // Import missing brochure products into Firestore
  Future<int> importProducts() async {
    final localProducts = await loadLocalProducts();

    return _db.runTransaction<int>((transaction) async {
      final missing = <ProductModel>[];

      for (final product in localProducts) {
        final document = await transaction.get(products.doc(product.id));

        if (!document.exists) {
          missing.add(product);
        }
      }

      for (final product in missing) {
        transaction.set(products.doc(product.id), product.toMap());
      }

      return missing.length;
    });
  }

  // Read products
  Stream<List<ProductModel>> getProducts() {
    return products.orderBy('name').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // Add product
  Future<void> addProduct(ProductModel product) async {
    await products.add(product.toMap());
  }

  // Update product
  Future<void> updateProduct(ProductModel product) async {
    await products.doc(product.id).update(product.toMap());
  }

  // Delete product
  Future<void> deleteProduct(String id) async {
    await products.doc(id).delete();
  }

  // Update availability
  Future<void> updateAvailability(String id, bool available) async {
    await products.doc(id).update({'available': available});
  }
}
