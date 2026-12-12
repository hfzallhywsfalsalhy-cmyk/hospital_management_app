import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_management_app/models/appointment.dart';
import 'package:hospital_management_app/models/doctor.dart';
import 'package:hospital_management_app/models/patient.dart';
import 'package:hospital_management_app/utils/validators.dart';

void main() {
  group('AppValidators', () {
    test('يرفض الاسم الفارغ ويقبل الاسم الصحيح', () {
      expect(AppValidators.name(''), isNotNull);
      expect(AppValidators.name('أحمد'), isNull);
    });

    test('يتحقق من رقم الجوال والعمر', () {
      expect(AppValidators.phone('123'), isNotNull);
      expect(AppValidators.phone('050 123 4567'), isNull);
      expect(AppValidators.age('abc'), isNotNull);
      expect(AppValidators.age('35'), isNull);
      expect(AppValidators.age('140'), isNotNull);
    });
  });

  group('Patient', () {
    test('يحول البيانات من وإلى Map ويحافظ على القيم', () {
      const patient = Patient(
        name: 'أحمد محمد',
        phone: '0501234567',
        condition: 'فحص عام',
        age: 35,
        gender: 'ذكر',
      );

      final restored = Patient.fromMap(patient.toMap());
      expect(restored.name, patient.name);
      expect(restored.phone, patient.phone);
      expect(restored.age, patient.age);
      expect(restored.gender, patient.gender);
    });

    test('ينشئ نسخة معدلة دون تغيير النموذج الأصلي', () {
      const patient = Patient(
        name: 'أحمد',
        phone: '0500000000',
        condition: 'فحص',
        age: 30,
        gender: 'ذكر',
      );
      final updated = patient.copyWith(age: 31);

      expect(patient.age, 30);
      expect(updated.age, 31);
      expect(updated.name, patient.name);
    });
  });

  test('ينشئ نسخة موعد معدلة مع إبقاء الحقول الأخرى', () {
    final appointment = Appointment(
      patient: 'أحمد',
      doctor: 'د. سارة',
      specialty: 'باطنية',
      time: '09:00 ص',
      status: 'انتظار',
    );
    final updated = appointment.copyWith(status: 'مؤكد');

    expect(updated.status, 'مؤكد');
    expect(updated.patient, appointment.patient);
    expect(appointment.status, 'انتظار');
  });

  test('يحفظ الطبيب دون IconData ويعيد إنشاء رمز واجهة افتراضي', () {
    const doctor = Doctor(
      name: 'د. سارة',
      specialty: 'باطنية',
      status: 'متاحة',
      icon: Icons.favorite_outline,
    );
    final restored = Doctor.fromMap(doctor.toMap());

    expect(restored.name, doctor.name);
    expect(restored.specialty, doctor.specialty);
    expect(restored.status, doctor.status);
    expect(restored.icon, Icons.medical_services_outlined);
  });
}
