import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/study_document.dart';

/// DTO mapping Firestore documents to the [StudyDocument] domain entity.
class StudyDocumentModel {
  const StudyDocumentModel._();

  static StudyDocument fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
    DocumentKind kind,
  ) {
    final d = doc.data() ?? const {};
    return StudyDocument(
      id: doc.id,
      kind: kind,
      title: (d['title'] as String?) ?? (d['subject'] as String?) ?? '',
      subject: (d['subject'] as String?) ?? '',
      branch: (d['branch'] as String?) ?? '',
      year: (d['year'] as String?) ?? '',
      fileUrl: (d['fileUrl'] as String?) ?? '',
      fileSize: (d['fileSize'] as num?)?.toInt() ?? 0,
      examType: d['examType'] as String?,
      isApproved: (d['isApproved'] as bool?) ?? false,
    );
  }
}
