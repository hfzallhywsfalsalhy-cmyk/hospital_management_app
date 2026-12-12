import 'package:flutter/material.dart';

/// يمثل طبيبًا داخل المستشفى.
///
/// يحتفظ النموذج بالبيانات التي تحتاجها شاشة الأطباء ولوحة التحكم. وجوده
/// في ملف مستقل يمنع وضع بيانات الأطباء داخل الواجهة مباشرة، ويسهل حفظها
/// محليًا أو ربطها بقاعدة بيانات أخرى لاحقًا.
class Doctor {
  const Doctor({
    required this.name,
    required this.specialty,
    required this.status,
    required this.icon,
  });

  final String name;
  final String specialty;
  final String status;
  final IconData icon;

  /// ينشئ طبيبًا من بيانات Map عند استخدام التخزين المحلي مستقبلًا.
  factory Doctor.fromMap(Map<String, dynamic> map) {
    return Doctor(
      name: map['name'] as String? ?? '',
      specialty: map['specialty'] as String? ?? 'غير محدد',
      status: map['status'] as String? ?? 'غير متاح',
      icon: Icons.medical_services_outlined,
    );
  }

  /// يحول الطبيب إلى Map قابلة للتخزين.
  /// لا نحفظ IconData نفسها؛ فالرمز عنصر واجهة ويمكن اختياره عند العرض.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'status': status,
    };
  }

  /// ينشئ نسخة من الطبيب مع تحديث الحقول المطلوبة فقط.
  Doctor copyWith({
    String? name,
    String? specialty,
    String? status,
    IconData? icon,
  }) {
    return Doctor(
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      status: status ?? this.status,
      icon: icon ?? this.icon,
    );
  }
}
