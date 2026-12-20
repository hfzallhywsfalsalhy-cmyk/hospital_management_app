import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

/// خدمة دليل المستخدمين المسموح بعرضهم للحجز.
class DirectoryService {
  DirectoryService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _instance => _firestore ?? FirebaseFirestore.instance;

    /// يبث الأطباء المعتمدين فقط، ثم يرتبهم محليًا.
    Stream<List<UserProfile>> watchApprovedDoctors() {
    return _instance
        .collection('users')
        .where('role', isEqualTo: UserRole.doctor.name)
        .where('status', isEqualTo: AccountStatus.approved.name)
        .snapshots()
        .map((snapshot) {
      final doctors = snapshot.docs
          .map((doc) => UserProfile.fromMap(doc.data(), documentId: doc.id))
          .toList();
      doctors.sort((a, b) => a.fullName.compareTo(b.fullName));
      return doctors;
    });
  }
}
