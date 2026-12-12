/// يمثل موعدًا مرتبطًا بمريض وطبيب.
///
/// حقل `status` قابل للتغيير لأن المستخدم يستطيع تأكيد الموعد أو إعادته
/// إلى قائمة الانتظار من شاشة المواعيد.
class Appointment {
  final String patient;
  final String doctor;
  final String specialty;
  final String time;
  String status;

  Appointment({
    required this.patient,
    required this.doctor,
    required this.specialty,
    required this.time,
    required this.status,
  });

  /// ينشئ نسخة من الموعد مع تحديث الحقول التي تغيرت في نموذج التعديل.
  Appointment copyWith({
    String? patient,
    String? doctor,
    String? specialty,
    String? time,
    String? status,
  }) {
    return Appointment(
      patient: patient ?? this.patient,
      doctor: doctor ?? this.doctor,
      specialty: specialty ?? this.specialty,
      time: time ?? this.time,
      status: status ?? this.status,
    );
  }
}
