import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/document_filter.dart';
import '../../domain/repositories/study_document_repository.dart';
import '../models/study_document_model.dart';

/// Firestore-backed repository for Notes and PYQs. Only approved documents are
/// returned; queries are server-filtered and cursor-paginated. Backed by the
/// composite indexes defined in firestore.indexes.json.
class FirestoreStudyDocumentDataSource implements StudyDocumentRepository {
  FirestoreStudyDocumentDataSource({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<DocumentPage> fetch(
    DocumentFilter filter, {
    Object? cursor,
    int limit = 20,
  }) async {
    Query<Map<String, dynamic>> q = _db
        .collection(filter.kind.collection)
        .where('isApproved', isEqualTo: true);

    if (filter.subject != null) {
      q = q.where('subject', isEqualTo: filter.subject);
    }
    if (filter.branch != null) {
      q = q.where('branch', isEqualTo: filter.branch);
    }
    if (filter.year != null) {
      q = q.where('year', isEqualTo: filter.year);
    }
    q = q.orderBy('createdAt', descending: true).limit(limit);
    if (cursor is DocumentSnapshot) q = q.startAfterDocument(cursor);

    final snap = await q.get();
    final items = snap.docs
        .map((d) => StudyDocumentModel.fromDoc(d, filter.kind))
        .toList();

    return DocumentPage(
      items: items,
      cursor: snap.docs.isNotEmpty ? snap.docs.last : null,
      hasMore: snap.docs.length == limit,
    );
  }
}
