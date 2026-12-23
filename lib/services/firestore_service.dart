import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  final _auth = AuthService();

  // Get current user's UID
  String get _uid {
    final user = _auth.currentUser;

    if (user == null) throw StateError('Please sign in first.');

    return user.uid;
  }

  // Reference to the user's document
  DocumentReference<Map<String, dynamic>> get _profile =>
      _db.collection('users').doc(_uid);

  // Convert Firestore document into UserModel
  UserModel? _decode(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    return data == null ? null : UserModel.fromMap(doc.id, data);
  }

  // READ - Get user profile
  Future<UserModel?> getProfile() async {
    return _decode(await _profile.get());
  }

  // Listen to real-time profile changes
  Stream<UserModel?> watchProfile() {
    return _profile.snapshots().map(_decode);
  }

  // Validate profile details
  Map<String, String> _details(String name, String phone) {
    name = name.trim();
    phone = phone.trim();

    if (name.isEmpty || name.length > 100) {
      throw ArgumentError('Enter a name of 1 to 100 characters.');
    }

    if (phone.length > 20) {
      throw ArgumentError('Phone number must be at most 20 characters.');
    }

    return {'name': name, 'phone': phone};
  }

  // CREATE - Save user profile
  Future<bool> createProfile({
    required String name,
    required String phone,
  }) async {
    final ref = _profile;
    final email = _auth.currentUser?.email;

    if (email == null) {
      throw StateError('An email account is required.');
    }

    final details = _details(name, phone);

    final profile = UserModel(
      uid: ref.id,
      name: details['name']!,
      email: email,
      phone: details['phone']!,
    );

    return _db.runTransaction<bool>((transaction) async {
      final existing = await transaction.get(ref);

      if (existing.exists) return false;

      transaction.set(ref, profile.toMap());

      return true;
    });
  }

  // UPDATE - Edit user profile
  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    await _profile.update(_details(name, phone));
  }
}
