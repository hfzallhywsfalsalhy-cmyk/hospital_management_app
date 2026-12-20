import 'package:flutter_test/flutter_test.dart';

import '../lib/models/booking_appointment.dart';

void main() {
  test('يحافظ نموذج الموعد على المعرفات والحالة', () {
    final appointment = BookingAppointment(
      id: 'appointment-1',
      patientId: 'patient-1',
      doctorId: 'doctor-1',
      patientName: 'مريض تجريبي',
      doctorName: 'طبيب تجريبي',
      specialty: 'باطنية',
      date: DateTime(2026, 12, 20),
      time: '10:00',
      status: BookingStatus.pending,
    );

    final restored = BookingAppointment.fromMap(
      appointment.toMap(),
      documentId: appointment.id,
    );

    expect(restored.id, appointment.id);
    expect(restored.patientId, appointment.patientId);
    expect(restored.doctorId, appointment.doctorId);
    expect(restored.status, BookingStatus.pending);
  });
}
