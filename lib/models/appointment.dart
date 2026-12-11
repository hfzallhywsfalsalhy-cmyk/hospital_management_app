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
}
