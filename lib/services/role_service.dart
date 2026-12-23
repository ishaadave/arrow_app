import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_service.dart';

class RoleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final AuthService _auth = AuthService();

  // Identify role from Firestore document

  String _identifyRole(DocumentSnapshot<Map<String, dynamic>> document) {
    // Users without staff documents are customers

    if (!document.exists) {
      return 'customer';
    }

    final data = document.data();

    final role = data?['role'];

    if (role == 'owner') {
      return 'owner';
    }

    if (role == 'retailer') {
      return 'retailer';
    }

    throw Exception('Invalid staff role');
  }

  // Get role once

  Future<String> getUserRole() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    final document = await _db
        .collection('staff')
        .doc(user.uid)
        .get(const GetOptions(source: Source.server));

    return _identifyRole(document);
  }

  // Listen to role changes in real time

  Stream<String> watchUserRole() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.error(Exception('User is not logged in'));
    }

    return _db
        .collection('staff')
        .doc(user.uid)
        .snapshots(includeMetadataChanges: true)
        .where((document) => !document.metadata.isFromCache)
        .map(_identifyRole)
        .distinct();
  }
}
