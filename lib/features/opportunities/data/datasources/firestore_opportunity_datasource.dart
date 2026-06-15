import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/entities/opportunity_filter.dart';
import '../../domain/repositories/opportunity_repository.dart';
import '../models/opportunity_model.dart';

/// Firestore-backed repository. Uses server-side `where` filters ordered by
/// `deadline` and `startAfterDocument` cursors (never offset) so queries stay
/// O(page) regardless of collection size. Backed by composite indexes.
class FirestoreOpportunityDataSource implements OpportunityRepository {
  FirestoreOpportunityDataSource({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthException('Not signed in');
    return uid;
  }

  @override
  Future<OpportunityPage> fetch(
    OpportunityFilter filter, {
    Object? cursor,
    int limit = 20,
  }) async {
    Query<Map<String, dynamic>> q =
        _db.collection(filter.type.collection).where('isActive', isEqualTo: true);

    if (filter.branch != null) {
      q = q.where('branchTags', arrayContains: filter.branch);
    }
    if (filter.searchPrefix != null && filter.searchPrefix!.isNotEmpty) {
      final p = filter.searchPrefix!;
      // Prefix range query on a normalized title field.
      q = q
          .orderBy('titleLower')
          .startAt([p]).endAt(['$p\uf8ff']);
    } else {
      q = q.orderBy('deadline');
    }

    q = q.limit(limit);
    if (cursor is DocumentSnapshot) q = q.startAfterDocument(cursor);

    final snap = await q.get();
    final items = snap.docs
        .map((d) => OpportunityModel.fromDoc(d, filter.type))
        .toList();

    return OpportunityPage(
      items: items,
      cursor: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length == limit,
    );
  }

  @override
  Future<void> save(Opportunity opportunity) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('saved')
        .doc(opportunity.id)
        .set(OpportunityModel.toSaved(opportunity));
  }

  @override
  Future<void> unsave(String opportunityId) async {
    await _db
        .collection('users')
        .doc(_uid)
        .collection('saved')
        .doc(opportunityId)
        .delete();
  }

  @override
  Stream<Set<String>> savedIds() => _db
      .collection('users')
      .doc(_uid)
      .collection('saved')
      .snapshots()
      .map((s) => s.docs.map((d) => d.id).toSet());
}
