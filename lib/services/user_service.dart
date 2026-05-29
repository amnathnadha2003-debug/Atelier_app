import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  // Stream of user profile data
  Stream<Map<String, dynamic>?> getUserProfile() {
    if (_uid == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(_uid)
        .snapshots()
        .map((snap) => snap.data());
  }

  // Update user profile
  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // Also update Firebase Auth display name if provided
    if (data['name'] != null) {
      await _auth.currentUser?.updateDisplayName(data['name']);
    }
  }

  // Get current user name (quick access)
  String get currentUserName =>
      _auth.currentUser?.displayName ?? 'Atelier Member';

  // Get current user email
  String get currentUserEmail => _auth.currentUser?.email ?? '';
}
