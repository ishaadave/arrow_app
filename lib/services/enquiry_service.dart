import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product_model.dart';

// Different enquiry dashboards
enum Inbox { customer, owner, retailer }

typedef Data = Map<String, dynamic>;

typedef Ticket = QueryDocumentSnapshot<Data>;

class EnquiryService {
  final db = FirebaseFirestore.instance;

  CollectionReference<Data> get items => db.collection('enquiries');

  User get user => FirebaseAuth.instance.currentUser!;

  // Create New Enquiry
  Future<void> submit(ProductModel p, String code, int qty, String note) async {
    final account = user;

    await items.add({
      'customerId': account.uid,

      'email': account.email,

      'productId': p.id,

      'product': p.name,

      'code': code,

      'quantity': qty,

      'message': note.trim(),

      'retailerId': '',

      'status': 'New',

      'reply': '',

      'createdAt': FieldValue.serverTimestamp(),

      'updatedAt': FieldValue.serverTimestamp(),

      'version': 1,
    });
  }

  // Fetch Enquiries According to Role
  Stream<List<Ticket>> watch(Inbox inbox) {
    Query<Data> query = items;

    // Customer's own enquiries
    if (inbox == Inbox.customer) {
      query = query.where('customerId', isEqualTo: user.uid);
    }
    // Retailer's assigned enquiries
    else if (inbox == Inbox.retailer) {
      query = query.where('retailerId', isEqualTo: user.uid);
    }

    // Owner receives all enquiries
    return query.snapshots().map((snapshot) {
      final docs = snapshot.docs.toList();

      int time(Ticket d) =>
          (d['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;

      docs.sort((a, b) => time(b).compareTo(time(a)));

      return docs;
    });
  }

  // Get Registered Retailers
  Future<List<Ticket>> retailers() async {
    final result = await db
        .collection('staff')
        .where('role', isEqualTo: 'retailer')
        .get();

    return result.docs;
  }

  // Update Status, Reply or Assignment
  Future<void> update(
    Ticket doc,
    String status,
    String reply, {
    String? retailerId,
  }) {
    return doc.reference.update({
      'retailerId': ?retailerId,

      'status': status,

      'reply': reply.trim(),

      'updatedAt': FieldValue.serverTimestamp(),

      'version': (doc['version'] as int) + 1,
    });
  }
}
