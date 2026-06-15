import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/opportunity.dart';

/// DTO mapping between Firestore documents and the [Opportunity] domain entity.
class OpportunityModel {
  const OpportunityModel._();

  static Opportunity fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
    OpportunityType type,
  ) {
    final d = doc.data() ?? const {};
    return Opportunity(
      id: doc.id,
      type: type,
      title: (d['title'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      organizer: (d['organizer'] as String?) ?? (d['provider'] as String?) ?? '',
      applyLink: d['applyLink'] as String?,
      deadline: (d['deadline'] as Timestamp?)?.toDate(),
      branchTags: List<String>.from(d['branchTags'] as List? ?? const []),
      yearTags: List<String>.from(d['yearTags'] as List? ?? const []),
      isActive: (d['isActive'] as bool?) ?? true,
    );
  }

  /// Minimal denormalized payload stored under the user's saved subcollection.
  static Map<String, Object?> toSaved(Opportunity o) => {
        'itemId': o.id,
        'itemType': o.type.collection,
        'title': o.title,
        'organizer': o.organizer,
        'savedAt': FieldValue.serverTimestamp(),
      };
}
