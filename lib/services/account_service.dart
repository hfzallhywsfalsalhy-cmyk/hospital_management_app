import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';

/// خدمة الحسابات والصلاحيات والموافقة على المستخدمين.
///
/// هذه الخدمة تفصل عمليات Firebase عن الشاشات، وتوفر نقطة واحدة لإنشاء
/// الحسابات وقراءة حالة الموافقة وإدارة طلبات التسجيل من لوحة المالك.
class AccountService {
  AccountService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth,
        _firestore = firestore;

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  FirebaseAuth get _authInstance => _auth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestoreInstance =>
      _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestoreInstance.collection('users');

  /// يسجل حسابًا جديدًا ثم ينشئ له ملفًا بحالة انتظار الموافقة.
  ///
  /// لا يسمح هذا المسار بإنشاء حساب مالك؛ المالك يُعيّن إداريًا فقط.
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String specialty = '',
  }) async {
    if (role == UserRole.owner) {
      throw StateError('لا يمكن إنشاء حساب مالك من شاشة التسجيل.');
    }

    final credential = await _authInstance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;

    if (user == null) {
      throw StateError('تعذر إنشاء حساب Firebase.');
    }

    final profile = UserProfile(
      uid: user.uid,
      fullName: fullName.trim(),
      email: email.trim(),
      role: role,
      status: AccountStatus.pending,
      phone: phone.trim(),
      specialty: specialty.trim(),
      createdAt: DateTime.now(),
    );

    try {
      await _usersCollection.doc(user.uid).set(profile.toMap());
      await user.updateDisplayName(profile.fullName);
      return profile;
    } catch (_) {
      // إذا فشل إنشاء الملف السحابي، نحذف حساب Auth غير المكتمل حتى لا
      // يبقى المستخدم في حالة يصعب إصلاحها من واجهة التطبيق.
      await user.delete();
      rethrow;
    }
  }

  /// يقرأ ملف المستخدم الحالي من Firestore.
  Future<UserProfile?> currentProfile() async {
    final uid = _authInstance.currentUser?.uid;
    if (uid == null) return null;
    final snapshot = await _usersCollection.doc(uid).get();
    if (!snapshot.exists || snapshot.data() == null) return null;
    return UserProfile.fromMap(snapshot.data()!, documentId: snapshot.id);
  }

  /// يراقب تغير ملف الحساب وحالة الموافقة بشكل مباشر.
  Stream<UserProfile?> watchCurrentProfile() {
    final uid = _authInstance.currentUser?.uid;
    if (uid == null) return Stream<UserProfile?>.value(null);

    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return UserProfile.fromMap(data, documentId: snapshot.id);
    });
  }

  /// يقرأ طلبات التسجيل التي لم يعتمدها المالك بعد.
  Stream<List<UserProfile>> watchPendingProfiles() {
    return _usersCollection
        .where('status', isEqualTo: AccountStatus.pending.name)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserProfile.fromMap(doc.data(), documentId: doc.id))
            .toList());
  }

  /// يوافق على حساب طبيب أو مريض.
  Future<void> approveProfile({
    required String uid,
    required String ownerUid,
  }) async {
    await _usersCollection.doc(uid).update({
      'status': AccountStatus.approved.name,
      'approvedAt': FieldValue.serverTimestamp(),
      'approvedBy': ownerUid,
      'rejectionReason': '',
    });
  }

  /// يرفض الحساب مع حفظ سبب الرفض لعرضه للمستخدم.
  Future<void> rejectProfile({
    required String uid,
    required String ownerUid,
    required String reason,
  }) async {
    await _usersCollection.doc(uid).update({
      'status': AccountStatus.rejected.name,
      'approvedBy': ownerUid,
      'rejectionReason': reason.trim(),
    });
  }

  /// يوقف حسابًا مقبولًا مؤقتًا دون حذف بياناته.
  Future<void> suspendProfile(String uid) async {
    await _usersCollection.doc(uid).update({
      'status': AccountStatus.suspended.name,
    });
  }

  /// يعيد حسابًا موقوفًا إلى حالة القبول.
  Future<void> reactivateProfile(String uid) async {
    await _usersCollection.doc(uid).update({
      'status': AccountStatus.approved.name,
      'rejectionReason': '',
    });
  }
}
