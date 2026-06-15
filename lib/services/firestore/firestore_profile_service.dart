import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/error/exceptions.dart';
import '../../features/profile/data/models/user_profile_model.dart';
import '../../features/profile/domain/entities/user_profile.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';

/// Firestore-backed profile repository. Reads and writes only the signed-in
/// user's own document. Updates are field-scoped to mutable fields; `role`,
/// `email`, and `uid` are never written from the client (also blocked by rules).
class FirestoreProfileService implements ProfileRepository {
  FirestoreProfileService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthException('Not signed in');
    return uid;
  }

  @override
  Stream<UserProfile?> watchProfile() => _db
      .collection('users')
      .doc(_uid)
      .snapshots()
      .map((doc) => doc.exists ? UserProfileModel.fromDoc(doc) : null);

  @override
  Future<void> updateProfile(UserProfile profile) async {
    final data = profile.toUpdate()
      ..['updatedAt'] = FieldValue.serverTimestamp();
    await _db.collection('users').doc(_uid).set(data, SetOptions(merge: true));
  }
}
