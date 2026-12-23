import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/product_model.dart';

final _db = FirebaseFirestore.instance;

typedef ShopData = Map<String, dynamic>;

// Customer shopping cart collection
CollectionReference<ShopData> _cart(String uid) {
  return _db.collection('users').doc(uid).collection('cart');
}

// Common error handling
Future<void> _run(
  BuildContext context,
  Future<void> Function() task,
  String success,
) async {
  String message = success;

  try {
    await task();
  } on FirebaseException catch (e) {
    message = 'Could not save (${e.code}). Check availability and try again.';
  } catch (e) {
    message = 'Item changed. Refresh and try again.';
  }

  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

// ======================================================
// ADD TO CART BUTTON
// ======================================================

Widget addToCart(BuildContext context, ProductModel p, String code, int qty) {
  final user = FirebaseAuth.instance.currentUser;

  return FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xff536b16),
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    icon: const Icon(Icons.add_shopping_cart),

    label: const Text(
      'Add to Cart',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),

    onPressed: user == null || !p.available || qty < 1 || qty > 999
        ? null
        : () => _run(context, () async {
            await _cart(user.uid).add({
              'productId': p.id,
              'product': p.name,
              'code': code,
              'quantity': qty,
            });
          }, 'Product added to cart'),
  );
}

// ======================================================
// OPEN CART BUTTON
// ======================================================

Widget cartButton(BuildContext context) {
  return OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      foregroundColor: const Color(0xff536b16),
      side: const BorderSide(color: Color(0xff536b16)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    icon: const Icon(Icons.shopping_cart_outlined),

    label: const Text(
      'My Shopping Cart',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),

    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CartScreen()),
      );
    },
  );
}

// ======================================================
// SHOPPING CART SCREEN
// ======================================================

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // Convert a cart item into an enquiry
  Future<void> requestQuote(User user, QueryDocumentSnapshot<ShopData> line) {
    final enquiry = _db.collection('enquiries').doc();

    return _db.runTransaction<void>((transaction) async {
      final current = (await transaction.get(line.reference)).data();

      if (current == null || current['quantity'] != line['quantity']) {
        throw StateError('Cart changed');
      }

      transaction.set(enquiry, {
        ...current,

        'customerId': user.uid,

        'email': user.email,

        'message': 'Please quote the total for this quantity.',

        'retailerId': '',

        'status': 'New',

        'reply': '',

        'version': 1,

        'createdAt': FieldValue.serverTimestamp(),

        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.delete(line.reference);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xffF8F9F5),

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'My Shopping Cart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: user == null
          ? const Center(child: Text('Please sign in'))
          : StreamBuilder<QuerySnapshot<ShopData>>(
              stream: _cart(user.uid).snapshots(),

              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(child: Text('Unable to load cart'));
                }

                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final lines = snap.data!.docs;

                // Empty cart
                if (lines.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shopping_cart_outlined,
                          size: 90,
                          color: Color(0xff789423),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Your cart is empty',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        const Text('Explore our collection and add products.'),

                        const SizedBox(height: 24),

                        FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                          },

                          icon: const Icon(Icons.storefront),

                          label: const Text('Continue Shopping'),
                        ),
                      ],
                    ),
                  );
                }

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 850),

                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),

                      itemCount: lines.length,

                      itemBuilder: (_, i) {
                        final line = lines[i];

                        final qty = line['quantity'] as int;

                        // Increase or decrease quantity
                        void change(int by) {
                          _run(
                            context,
                            () => line.reference.update({
                              'quantity': FieldValue.increment(by),
                            }),
                            'Quantity updated',
                          );
                        }

                        return Card(
                          color: Colors.white,
                          elevation: 1,

                          margin: const EdgeInsets.only(bottom: 16),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),

                          child: Padding(
                            padding: const EdgeInsets.all(20),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Row(
                                  children: [
                                    const CircleAvatar(
                                      backgroundColor: Color(0xffE8EED7),

                                      child: Icon(
                                        Icons.kitchen_outlined,
                                        color: Color(0xff536b16),
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: Text(
                                        line['product'],

                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 19,
                                        ),
                                      ),
                                    ),

                                    IconButton(
                                      tooltip: 'Remove product',

                                      onPressed: () {
                                        _run(
                                          context,
                                          line.reference.delete,
                                          'Product removed',
                                        );
                                      },

                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                Text("Product Code: ${line['code']}"),

                                const SizedBox(height: 8),

                                const Text(
                                  'Price will be provided by the owner.',

                                  style: TextStyle(color: Color(0xff536b16)),
                                ),

                                const Divider(height: 28),

                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,

                                  crossAxisAlignment: WrapCrossAlignment.center,

                                  children: [
                                    const Text(
                                      'Quantity',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    IconButton(
                                      onPressed: qty > 1
                                          ? () => change(-1)
                                          : null,

                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                    ),

                                    Text(
                                      '$qty',

                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    IconButton(
                                      onPressed: qty < 999
                                          ? () => change(1)
                                          : null,

                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
                                    ),

                                    FilledButton.icon(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xff536b16,
                                        ),
                                      ),

                                      onPressed: () {
                                        _run(
                                          context,
                                          () => requestQuote(user, line),
                                          'Quotation requested. Open My Enquiries to track it.',
                                        );
                                      },

                                      icon: const Icon(
                                        Icons.request_quote_outlined,
                                      ),

                                      label: const Text('Request Quotation'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ======================================================
// OWNER QUOTATION AND CUSTOMER ORDER TRACKING
// ======================================================

class OrderPanel extends StatelessWidget {
  final DocumentSnapshot<ShopData> enquiry;

  final bool owner;

  const OrderPanel({super.key, required this.enquiry, required this.owner});

  DocumentReference<ShopData> get ref {
    return _db.collection('orders').doc(enquiry.id);
  }

  // ===================================================
  // OWNER SENDS QUOTATION
  // ===================================================

  Future<void> quote(BuildContext context) async {
    final form = GlobalKey<FormState>();

    int amount = 0;

    final price = await showDialog<int>(
      context: context,

      builder: (c) {
        return AlertDialog(
          title: const Text('Send Quotation'),

          content: Form(
            key: form,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  enquiry['product'],

                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text("Quantity: ${enquiry['quantity']}"),

                const SizedBox(height: 16),

                TextFormField(
                  autofocus: true,

                  decoration: const InputDecoration(
                    labelText: 'Total Amount',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(),
                    hintText: '2500.00',
                  ),

                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  validator: (input) {
                    final text = input?.trim() ?? '';

                    if (!RegExp(
                      r'^[0-9]{1,8}([.][0-9]{1,2})?$',
                    ).hasMatch(text)) {
                      return 'Enter a valid amount';
                    }

                    final parts = text.split('.');

                    amount =
                        int.parse(parts.first) * 100 +
                        (parts.length == 2
                            ? int.parse(parts.last.padRight(2, '0'))
                            : 0);

                    if (amount <= 0) {
                      return 'Enter an amount greater than zero';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 12),

                const Text(
                  'Enter the total price for all units, including any applicable charges.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(c, amount);
                }
              },

              child: const Text('Send Quotation'),
            ),
          ],
        );
      },
    );

    if (price == null || !context.mounted) return;

    await _run(
      context,
      () => ref.set({
        'totalPaise': price,
        'status': 'Quoted',
        'updatedAt': FieldValue.serverTimestamp(),
      }),
      'Quotation sent successfully',
    );
  }

  // ===================================================
  // UPDATE ORDER STATUS
  // ===================================================

  Future<void> change(BuildContext context, String next, String total) async {
    final yes = await showDialog<bool>(
      context: context,

      builder: (c) {
        return AlertDialog(
          title: Text(
            next == 'Ordered'
                ? 'Confirm your order?'
                : 'Change status to $next?',
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                enquiry['product'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Text("Quantity: ${enquiry['quantity']}"),

              const SizedBox(height: 8),

              Text(
                'Total: $total',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xff536b16),
                  fontSize: 20,
                ),
              ),

              if (next == 'Ordered') ...[
                const SizedBox(height: 12),

                const Text(
                  'By confirming, you accept this quotation and place your order.',
                ),
              ],
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Back'),
            ),

            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (yes != true || !context.mounted) return;

    await _run(
      context,
      () => ref.update({
        'status': next,
        'updatedAt': FieldValue.serverTimestamp(),
      }),
      next == 'Ordered'
          ? 'Order placed successfully!'
          : 'Status updated successfully',
    );
  }

  // Order status colours
  Color statusColor(String status) {
    switch (status) {
      case 'Quoted':
        return Colors.orange.shade800;

      case 'Ordered':
        return Colors.blue.shade700;

      case 'Processing':
        return Colors.deepPurple;

      case 'Dispatched':
        return Colors.indigo;

      case 'Delivered':
        return Colors.green.shade700;

      case 'Cancelled':
      case 'Withdrawn':
      case 'Declined':
        return Colors.red.shade700;

      default:
        return Colors.grey;
    }
  }

  // ===================================================
  // ORDER PROGRESS INDICATOR
  // ===================================================

  Widget tracking(String status) {
    const stages = ['Ordered', 'Processing', 'Dispatched', 'Delivered'];

    final current = stages.indexOf(status);

    if (current == -1) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const SizedBox(height: 18),

        const Text(
          'Order Tracking',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),

        const SizedBox(height: 12),

        LinearProgressIndicator(
          value: (current + 1) / stages.length,
          minHeight: 7,
          backgroundColor: const Color(0xffE5E9DC),
          color: const Color(0xff789423),
          borderRadius: BorderRadius.circular(10),
        ),

        const SizedBox(height: 14),

        for (int i = 0; i < stages.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),

            child: Row(
              children: [
                Icon(
                  i <= current
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,

                  color: i <= current ? const Color(0xff789423) : Colors.grey,

                  size: 21,
                ),

                const SizedBox(width: 10),

                Text(
                  stages[i],

                  style: TextStyle(
                    fontWeight: i == current
                        ? FontWeight.bold
                        : FontWeight.normal,

                    color: i <= current ? const Color(0xff536b16) : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ===================================================
  // QUOTATION AND ORDER INTERFACE
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<ShopData>>(
      stream: ref.snapshots(),

      builder: (context, snap) {
        if (snap.hasError) {
          return const Text(
            'Unable to load quotation',
            style: TextStyle(color: Colors.red),
          );
        }

        if (!snap.hasData) {
          return const LinearProgressIndicator();
        }

        final data = snap.data!.data();

        // No quotation available yet
        if (data == null) {
          if (enquiry['status'] == 'Completed') {
            return const SizedBox.shrink();
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),

            child: owner
                ? FilledButton.icon(
                    onPressed: () => quote(context),

                    icon: const Icon(Icons.request_quote_outlined),

                    label: const Text('Send Quotation'),
                  )
                : const Row(
                    children: [
                      Icon(Icons.schedule, color: Colors.orange),

                      SizedBox(width: 8),

                      Expanded(
                        child: Text(
                          'Awaiting owner quotation',
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
          );
        }

        final status = data['status'] as String;

        final total = '₹${(data['totalPaise'] / 100).toStringAsFixed(2)}';

        final updated = (data['updatedAt'] as Timestamp?)?.toDate().toLocal();

        // Available actions according to user role
        final actions = switch (status) {
          'Quoted' => owner ? ['Withdrawn'] : ['Ordered', 'Declined'],

          'Ordered' when owner => ['Processing', 'Cancelled'],

          'Processing' when owner => ['Dispatched', 'Cancelled'],

          'Dispatched' when owner => ['Delivered'],

          _ => <String>[],
        };

        return Container(
          width: double.infinity,

          margin: const EdgeInsets.symmetric(vertical: 14),

          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: const Color(0xffF6F8F0),

            borderRadius: BorderRadius.circular(16),

            border: Border.all(color: const Color(0xffDDE5C9)),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Text(
                'Quotation & Order Details',

                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              Text(
                total,

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 26,
                  color: Color(0xff536b16),
                ),
              ),

              const SizedBox(height: 6),

              Text("Total for ${enquiry['quantity']} unit(s)"),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),

                decoration: BoxDecoration(
                  color: statusColor(status).withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  status,

                  style: TextStyle(
                    color: statusColor(status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SelectableText(
                'Reference: ${enquiry.id}',

                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),

              if (updated != null)
                Text(
                  'Updated: ${updated.toString().split('.').first}',

                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),

              // Customer order tracking
              tracking(status),

              if (actions.isNotEmpty) const SizedBox(height: 16),

              Wrap(
                spacing: 10,
                runSpacing: 10,

                children: [
                  for (final next in actions)
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            next == 'Declined' ||
                                next == 'Cancelled' ||
                                next == 'Withdrawn'
                            ? Colors.red.shade700
                            : const Color(0xff536b16),
                      ),

                      onPressed: () {
                        change(context, next, total);
                      },

                      child: Text(switch (next) {
                        'Ordered' => 'Accept & Place Order',

                        'Declined' => 'Decline',

                        'Withdrawn' => 'Withdraw Quotation',

                        'Cancelled' => 'Cancel Order',

                        _ => 'Mark $next',
                      }),
                    ),
                ],
              ),

              if (status == 'Delivered') ...[
                const SizedBox(height: 10),

                const Text(
                  'Order delivered successfully.',

                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
