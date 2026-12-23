import 'dart:convert';

import 'package:arrow_app/models/product_model.dart';
import 'package:arrow_app/models/user_model.dart';
import 'package:arrow_app/services/product_api_service.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  // ==========================================
  // TEST 1 - PRODUCT DATA FROM BROCHURE
  // ==========================================

  test('Brochure data produces the correct asset paths', () {
    final p = ProductModel.fromJson([
      '10_0',
      'Basket',
      'Flat Line',
      'Storage',
      ['A1'],
      '10_1',
    ]);

    expect(p.image, 'assets/products/10_0.jpg');

    expect(p.specification, 'assets/products/10_1.jpg');

    expect(p.codes, ['A1']);
  });

  // ==========================================
  // TEST 2 - PRODUCT MODEL CONVERSION
  // ==========================================

  test('Product keeps its codes and unavailable status', () {
    final p = ProductModel.fromMap('p1', {
      'name': 'Basket',
      'codes': ['A1', 'A2'],
      'available': false,
    });

    final copy = ProductModel.fromMap(p.id, p.toMap());

    expect(copy.name, 'Basket');

    expect(copy.codes, ['A1', 'A2']);

    expect(copy.available, isFalse);
  });

  // ==========================================
  // TEST 3 - CUSTOMER PROFILE MODEL
  // ==========================================

  test('Profile preserves creation time and defaults missing phone', () {
    final date = Timestamp(100, 0);

    final user = UserModel.fromMap('u1', {
      'name': 'Test Customer',
      'email': 'test@example.com',
      'createdAt': date,
    });

    expect(user.uid, 'u1');

    expect(user.toMap(), {
      'name': 'Test Customer',
      'email': 'test@example.com',
      'phone': '',
      'createdAt': date,
    });
  });

  // ==========================================
  // REST API SERVICE
  // ==========================================

  final api = ProductApiService();

  // Sample Firestore REST API response

  final doc = {
    'name': 'projects/demo/databases/(default)/documents/products/p1',

    'fields': {
      'name': {'stringValue': 'Basket'},

      'category': {'stringValue': 'Flat Line'},

      'description': {'stringValue': 'Storage'},

      'image': {'stringValue': 'basket.jpg'},

      'specification': {'stringValue': 'spec.jpg'},

      'available': {'booleanValue': true},

      'codes': {
        'arrayValue': {
          'values': [
            {'stringValue': 'A1'},
          ],
        },
      },
    },
  };

  // ==========================================
  // TEST 4 - HTTP GET REQUEST
  // ==========================================

  test('GET follows the next page token and loads both pages', () async {
    var calls = 0;

    final items = await http.runWithClient(
      api.allProducts,

      () => MockClient((request) async {
        calls++;

        expect(request.method, 'GET');

        expect(request.url.path, endsWith('/documents/products'));

        // First page response

        if (calls == 1) {
          expect(request.url.queryParameters['pageToken'], isNull);

          return http.Response(
            jsonEncode({
              'documents': [doc],
              'nextPageToken': 'page2',
            }),
            200,
          );
        }

        // Second page response

        expect(calls, 2);

        expect(request.url.queryParameters['pageToken'], 'page2');

        return http.Response(
          jsonEncode({
            'documents': [
              {...doc, 'name': 'products/p2'},
            ],
          }),
          200,
        );
      }),
    );

    expect(items.map((p) => p.id), ['p1', 'p2']);

    expect(items.first.codes, ['A1']);
  });

  // ==========================================
  // TEST 5 - HTTP POST AND CATEGORY FILTER
  // ==========================================

  test('POST filters products by category and skips metadata', () async {
    final items = await http.runWithClient(
      () => api.byCategory('Flat Line'),

      () => MockClient((request) async {
        expect(request.method, 'POST');

        expect(request.url.path, endsWith('/documents:runQuery'));

        final query = jsonDecode(request.body)['structuredQuery'];

        expect(query['where']['fieldFilter'], {
          'field': {'fieldPath': 'category'},

          'op': 'EQUAL',

          'value': {'stringValue': 'Flat Line'},
        });

        return http.Response(
          jsonEncode([
            {'readTime': '2026-01-01T00:00:00Z'},
            {'document': doc},
          ]),
          200,
        );
      }),
    );

    expect(items.single.category, 'Flat Line');
  });

  // ==========================================
  // TEST 6 - HTTP ERROR HANDLING
  // ==========================================

  test('HTTP 403 reports a permission error', () {
    expect(
      () => api.decode(http.Response('{}', 403)),

      throwsA(predicate((e) => e.toString().contains('HTTP 403'))),
    );
  });

  // ==========================================
  // TEST 7 - INVALID JSON HANDLING
  // ==========================================

  test('Invalid JSON throws FormatException', () {
    expect(
      () => api.decode(http.Response('bad JSON', 200)),

      throwsFormatException,
    );
  });
}
