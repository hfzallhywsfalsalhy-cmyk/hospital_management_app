import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/booking_appointment.dart';

/// نتيجة محاولة إنشاء حجز جديد.
enum BookingResult {
  success,
  slotTaken,
}

/// خدمة المواعيد السحابية الخاصة بالمريض والطبيب والمالك.
class AppointmentService {
  AppointmentService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _instance => _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _appointments =>
      _instance.collection('appointments');

  /// يحاول إنشاء حجز، ويرفضه إذا كان للطبيب موعد نشط في نفس التاريخ والوقت.
  Future<BookingResult> bookAppointment(BookingAppointment appointment) async {
    final dayStart = DateTime(
      appointment.date.year,
      appointment.date.month,
      appointment.date.day,
    );
    final dayEnd = dayStart.add(const Duration(days: 1));

    final existing = await _appointments
        .where('doctorId', isEqualTo: appointment.doctorId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(dayStart))
        .where('date', isLessThan: Timestamp.fromDate(dayEnd))
        .where('time', isEqualTo: appointment.time)
        .get();

    final hasActiveConflict = existing.docs.any((doc) {
      final status = doc.data()['status'] as String?;
      return status != BookingStatus.cancelled.name &&
          status != BookingStatus.rejected.name;
    });

    if (hasActiveConflict) return BookingResult.slotTaken;

    await _appointments.add(appointment.toMap());
    return BookingResult.success;
  }

  /// يبث مواعيد المريض فقط بترتيب التاريخ.
  Stream<List<BookingAppointment>> watchPatientAppointments(String patientId) {
    return _appointments
        .where('patientId', isEqualTo: patientId)
        .orderBy('date', descending: false)
        .snapshots()
        .map(_mapSnapshot);
  }

  /// يبث مواعيد الطبيب فقط بترتيب التاريخ.
  Stream<List<BookingAppointment>> watchDoctorAppointments(String doctorId) {
    return _appointments
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('date', descending: false)
        .snapshots()
        .map(_mapSnapshot);
  }

  /// يحدّث حالة الموعد من الطبيب أو المالك بعد تطبيق قواعد Firestore.
  Future<void> updateStatus(String appointmentId, BookingStatus status) async {
    await _appointments.doc(appointmentId).update({'status': status.name});
  }

  /// يلغي موعدًا مع الاحتفاظ بالسجل للتقارير والمراجعة.
  Future<void> cancelAppointment(String appointmentId) async {
    await updateStatus(appointmentId, BookingStatus.cancelled);
  }

  List<BookingAppointment> _mapSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((doc) => BookingAppointment.fromMap(doc.data(), documentId: doc.id))
        .toList();
  }
}
