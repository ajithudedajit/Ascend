import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../onboarding/domain/entities/student_profile.dart';
import '../../domain/entities/user_profile.dart';

/// DTO mapping the users/{uid} document to the [UserProfile] domain entity.
class UserProfileModel {
  const UserProfileModel._();

  static UserProfile fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return UserProfile(
      uid: doc.id,
      email: (d['email'] as String?) ?? '',
      displayName: (d['displayName'] as String?) ?? '',
      year: _year(d['year'] as String?),
      branch: _branch(d['branch'] as String?),
      photoUrl: d['photoUrl'] as String?,
    );
  }

  static Year? _year(String? v) {
    if (v == null) return null;
    for (final y in Year.values) {
      if (y.value == v) return y;
    }
    return null;
  }

  static Branch? _branch(String? v) {
    if (v == null) return null;
    for (final b in Branch.values) {
      if (b.value == v) return b;
    }
    return null;
  }
}
