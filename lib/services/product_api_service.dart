import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_model.dart';

class ProductApiService {
  // Firebase REST API URL

  static const base =
      'https://firestore.googleapis.com/v1/projects/'
      'arrow-app-9e08d/databases/(default)/documents';

  // Check HTTP response and decode JSON

  dynamic decode(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('Firestore returned HTTP ${response.statusCode}');
    }

    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  // Convert Firestore JSON into ProductModel

  ProductModel product(Map<String, dynamic> doc) {
    final fields = doc['fields'] as Map<String, dynamic>;

    final codes = fields['codes']?['arrayValue']?['values'] as List? ?? [];

    return ProductModel.fromMap((doc['name'] as String).split('/').last, {
      'name': fields['name']['stringValue'],

      'category': fields['category']['stringValue'],

      'description': fields['description']['stringValue'],

      'available': fields['available']['booleanValue'],

      'image': fields['image']['stringValue'],

      'specification': fields['specification']['stringValue'],

      'codes': codes.map((c) => c['stringValue'] as String).toList(),
    });
  }

  // ==========================================
  // HTTP GET REQUEST
  // ==========================================

  Future<List<ProductModel>> allProducts() async {
    final items = <ProductModel>[];

    String? token;

    do {
      final uri = Uri.parse(
        '$base/products',
      ).replace(queryParameters: {'pageSize': '100', 'pageToken': ?token});

      final response = await http.get(uri).timeout(const Duration(seconds: 20));

      final data = decode(response) as Map<String, dynamic>;

      for (final d in data['documents'] ?? []) {
        items.add(product(d));
      }

      token = data['nextPageToken'] as String?;
    } while (token != null && token.isNotEmpty);

    return items;
  }

  // ==========================================
  // HTTP POST REQUEST
  // ==========================================

  Future<List<ProductModel>> byCategory(String category) async {
    final body = {
      'structuredQuery': {
        'from': [
          {'collectionId': 'products'},
        ],

        'where': {
          'fieldFilter': {
            'field': {'fieldPath': 'category'},

            'op': 'EQUAL',

            'value': {'stringValue': category},
          },
        },
      },
    };

    final response = await http
        .post(
          Uri.parse('$base:runQuery'),

          headers: {'Content-Type': 'application/json'},

          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));

    final rows = decode(response) as List;

    return [
      for (final row in rows)
        if (row['document'] != null) product(row['document']),
    ];
  }
}
