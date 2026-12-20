import 'package:cloud_firestore/cloud_firestore.dart';

/// أدوار المستخدمين داخل النظام الطبي.
enum UserRole {
  owner,
  doctor,
  patient,
}

/// حالات حساب المستخدم قبل وبعد مراجعة مالك النظام.
enum AccountStatus {
  pending,
  approved,
  rejected,
  suspended,
}

/// يمثل الملف العام للمستخدم المرتبط بحساب Firebase Authentication.
///
/// يحفظ هذا النموذج بيانات الصلاحيات والموافقة في Firestore، بينما تبقى
/// كلمة المرور داخل Firebase Authentication ولا تُخزّن في قاعدة البيانات.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.status,
    this.phone = '',
    this.specialty = '',
    this.rejectionReason = '',
    this.createdAt,
    this.approvedAt,
    this.approvedBy = '',
  });

  final String uid;
  final String fullName;
  final String email;
  final UserRole role;
  final AccountStatus status;
  final String phone;
  final String specialty;
  final String rejectionReason;
  final DateTime? createdAt;
  final DateTime? approvedAt;
  final String approvedBy;

  /// يحول قيمة الدور النصية إلى قيمة enum آمنة.
  static UserRole roleFromString(String? value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => UserRole.patient,
    );
  }

  /// يحول حالة الحساب النصية إلى قيمة enum آمنة.
  static AccountStatus statusFromString(String? value) {
    return AccountStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => AccountStatus.pending,
    );
  }

  /// ينشئ ملف مستخدم من سجل Firestore أو من بيانات اختبار.
  factory UserProfile.fromMap(Map<String, dynamic> map, {String? documentId}) {
    DateTime? readDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return UserProfile(
      uid: (map['uid'] as String?)?.trim().isNotEmpty == true
          ? map['uid'] as String
          : documentId ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: roleFromString(map['role'] as String?),
      status: statusFromString(map['status'] as String?),
      phone: map['phone'] as String? ?? '',
      specialty: map['specialty'] as String? ?? '',
      rejectionReason: map['rejectionReason'] as String? ?? '',
      createdAt: readDate(map['createdAt']),
      approvedAt: readDate(map['approvedAt']),
      approvedBy: map['approvedBy'] as String? ?? '',
    );
  }

  /// يحول الملف إلى بيانات قابلة للحفظ في Firestore.
  Map<String, dynamic> toMap({bool includeDates = true}) {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'role': role.name,
      'status': status.name,
      'phone': phone,
      'specialty': specialty,
      'rejectionReason': rejectionReason,
      'approvedBy': approvedBy,
      if (includeDates) ...{
        'createdAt': createdAt == null
            ? FieldValue.serverTimestamp()
            : Timestamp.fromDate(createdAt!),
        'approvedAt': approvedAt == null
            ? null
            : Timestamp.fromDate(approvedAt!),
      },
    };
  }

  /// ينشئ نسخة محدثة دون تغيير بقية بيانات الحساب.
  UserProfile copyWith({
    String? fullName,
    String? phone,
    String? specialty,
    UserRole? role,
    AccountStatus? status,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? approvedAt,
    String? approvedBy,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      role: role ?? this.role,
      status: status ?? this.status,
      phone: phone ?? this.phone,
      specialty: specialty ?? this.specialty,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      approvedBy: approvedBy ?? this.approvedBy,
    );
  }
}
