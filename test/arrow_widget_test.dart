import 'package:arrow_app/models/product_model.dart';

import 'package:arrow_app/screens/common/enquiries_screen.dart';
import 'package:arrow_app/screens/common/shopping.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// ==========================================
// SAMPLE FIRESTORE ENQUIRY
// ==========================================

// Provides sample enquiry data during testing.
// No live Firebase document is required.

class SampleEnquiry extends Fake implements DocumentSnapshot<ShopData> {
  @override
  dynamic operator [](Object field) {
    return {'product': 'Basket', 'quantity': 2}[field];
  }
}

// ==========================================
// COMMON TEST APPLICATION
// ==========================================

Widget page(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );
}

// ==========================================
// SAMPLE PRODUCT ENQUIRY
// ==========================================

Widget enquiry(int qty, {bool available = true}) {
  return page(
    SubmitEnquiryButton(
      product: ProductModel.fromMap('p1', {
        'name': 'Basket',

        'available': available,

        'codes': ['A1'],
      }),

      code: 'A1',

      quantity: qty,
    ),
  );
}

void main() {
  // ==========================================
  // TEST 1 - UNAVAILABLE PRODUCT
  // ==========================================

  testWidgets('Unavailable product cannot be submitted', (tester) async {
    await tester.pumpWidget(enquiry(1, available: false));

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));

    expect(button.onPressed, isNull);
  });

  // ==========================================
  // TEST 2 - QUANTITY VALIDATION
  // ==========================================

  testWidgets('Quantity limits are 1 through 999', (tester) async {
    for (final qty in [0, 1, 999, 1000]) {
      await tester.pumpWidget(enquiry(qty));

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));

      expect(button.onPressed != null, qty == 1 || qty == 999);
    }

    expect(find.text('Maximum 999 units per enquiry.'), findsOneWidget);
  });

  // ==========================================
  // TEST 3 - ENQUIRY CONFIRMATION AND CANCEL
  // ==========================================

  testWidgets('Customer checks details and cancels an enquiry', (tester) async {
    await tester.pumpWidget(enquiry(2));

    // Click submit enquiry

    await tester.tap(find.text('Submit & Track Enquiry'));

    await tester.pumpAndSettle();

    // Verify product details

    expect(find.text('Basket'), findsOneWidget);

    expect(find.text('Product Code: A1'), findsOneWidget);

    expect(find.text('Quantity: 2'), findsOneWidget);

    // Enter customer message

    await tester.enterText(find.byType(TextField), 'Please send pricing');

    // Cancel enquiry

    await tester.tap(find.text('Cancel'));

    await tester.pumpAndSettle();

    // Confirmation dialog should disappear

    expect(find.byType(AlertDialog), findsNothing);

    // Original button should remain visible

    expect(find.text('Submit & Track Enquiry'), findsOneWidget);
  });

  // ==========================================
  // SAMPLE OWNER ORDER PANEL
  // ==========================================

  final panel = OrderPanel(enquiry: SampleEnquiry(), owner: true);

  // ==========================================
  // TEST 4 - OWNER QUOTATION VALIDATION
  // ==========================================

  testWidgets('Owner cannot quote zero or three decimal places', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => panel.quote(context),

            child: const Text('Quote'),
          ),
        ),
      ),
    );

    // Open quotation dialog

    await tester.tap(find.text('Quote'));

    await tester.pumpAndSettle();

    // Invalid quotation amounts

    for (final entry in {
      '0': 'Enter an amount greater than zero',

      '12.345': 'Enter a valid amount',
    }.entries) {
      await tester.enterText(find.byType(TextFormField), entry.key);

      await tester.tap(find.widgetWithText(FilledButton, 'Send Quotation'));

      await tester.pumpAndSettle();

      // Verify validation message

      expect(find.text(entry.value), findsOneWidget);
    }

    await tester.tap(find.text('Cancel'));

    await tester.pumpAndSettle();
  });

  // ==========================================
  // TEST 5 - ORDER TRACKING PROGRESS
  // ==========================================

  testWidgets('Order progress advances through four stages', (tester) async {
    const stages = ['Ordered', 'Processing', 'Dispatched', 'Delivered'];

    for (var i = 0; i < stages.length; i++) {
      await tester.pumpWidget(page(panel.tracking(stages[i])));

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      // Verify progress percentage

      expect(bar.value, (i + 1) / 4);

      // Verify completed stage icons

      expect(find.byIcon(Icons.check_circle), findsNWidgets(i + 1));
    }
  });

  // ==========================================
  // TEST 6 - CANCELLED OR UNACCEPTED ORDERS
  // ==========================================

  testWidgets('Unaccepted and cancelled orders hide delivery progress', (
    tester,
  ) async {
    for (final status in ['Quoted', 'Declined', 'Withdrawn', 'Cancelled']) {
      await tester.pumpWidget(page(panel.tracking(status)));

      expect(find.byType(LinearProgressIndicator), findsNothing);
    }
  });
}
