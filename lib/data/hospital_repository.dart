import 'package:flutter/foundation.dart';

import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/patient.dart';
import 'firestore_patient_service.dart';
import 'local_database.dart';

/// طبقة وسيطة بين الواجهات وقاعدة البيانات المحلية والسحابية.
///
/// الواجهة تتعامل مع النماذج فقط (`Patient`, `Appointment`, `Doctor`) دون
/// الاعتماد المباشر على Hive أو Firestore.
class HospitalRepository {
  HospitalRepository({
    LocalDatabase? database,
    FirestorePatientService? remotePatientService,
    this.enableRemoteSync = false,
  })  : _database = database ?? LocalDatabase.instance,
        _remotePatientService =
            remotePatientService ?? FirestorePatientService();

  final LocalDatabase _database;
  final FirestorePatientService _remotePatientService;
  final bool enableRemoteSync;

  /// يقرأ المرضى المحفوظين، ويعيد null إذا كان هذا أول تشغيل للتطبيق.
  Future<List<Patient>?> loadPatients() async {
    final records = await _database.readList(LocalDatabase.patientsKey);

    if (records == null) return null;

    var index = 0;
    var needsSave = false;

    final patients = records.map((record) {
      final patient = Patient.fromMap(record);

      if (patient.id.isNotEmpty) {
        return patient;
      }

      needsSave = true;
      index++;

      return patient.copyWith(
        id: 'legacy_patient_${DateTime.now().microsecondsSinceEpoch}_$index',
      );
    }).toList();

    // نحفظ المعرّفات الجديدة محلياً حتى لا تتكرر عملية إنشائها.
    if (needsSave) {
      await savePatients(patients);
    }

    return patients;
  }

  /// يزامن قائمة المرضى المحلية مع Firestore دون فقدان البيانات المحلية عند
  /// انقطاع الشبكة أو كون السحابة فارغة.
  Future<List<Patient>> syncPatients(List<Patient> localPatients) async {
    if (!enableRemoteSync) return localPatients;

    try {
      final remotePatients = await _remotePatientService.loadPatients();
      final mergedById = <String, Patient>{
        for (final patient in localPatients)
          if (patient.id.isNotEmpty) patient.id: patient,
      };

      // السجلات القادمة من السحابة تضيف الجديد وتحدّث المطابق دون حذف المحلي.
      for (final remote in remotePatients) {
        if (remote.id.isNotEmpty) {
          mergedById[remote.id] = remote;
        }
      }

      // رفع السجلات الموجودة محلياً فقط إلى Firestore حتى لا تضيع.
      final remoteIds = remotePatients.map((p) => p.id).toSet();
      final localOnly = localPatients
          .where((p) => p.id.isNotEmpty && !remoteIds.contains(p.id))
          .toList();
      if (localOnly.isNotEmpty) {
        await _remotePatientService.savePatients(localOnly);
      }

      final merged = mergedById.values.toList();
      await savePatients(merged);
      return merged;
    } catch (error) {
      debugPrint('تعذرت مزامنة المرضى مع Firestore: $error');
      return localPatients;
    }
  }

  /// يرفع مريضاً واحداً إلى Firestore عند تفعيل المزامنة.
  /// يعيد `true` عند نجاح الحفظ السحابي، و`false` عند التعذر أو عدم التفعيل.
  Future<bool> upsertPatientRemote(Patient patient) async {
    if (!enableRemoteSync || patient.id.isEmpty) return false;
    try {
      await _remotePatientService.savePatient(patient);
      return true;
    } catch (error) {
      debugPrint('تعذر حفظ المريض في Firestore: $error');
      return false;
    }
  }

  /// يحذف مريضاً من Firestore عند تفعيل المزامنة.
  Future<bool> deletePatientRemote(String patientId) async {
    if (!enableRemoteSync || patientId.isEmpty) return false;
    try {
      await _remotePatientService.deletePatient(patientId);
      return true;
    } catch (error) {
      debugPrint('تعذر حذف المريض من Firestore: $error');
      return false;
    }
  }

  /// يقرأ المواعيد المحفوظة، ويعيد null إذا لم توجد بيانات سابقة.
  Future<List<Appointment>?> loadAppointments() async {
    final records = await _database.readList(LocalDatabase.appointmentsKey);
    return records?.map(_appointmentFromMap).toList();
  }

  /// يحفظ قائمة المرضى كاملة بعد أي إضافة أو تعديل.
  Future<void> savePatients(List<Patient> patients) {
    final records = patients.map((patient) => patient.toMap()).toList();
    return _database.writeList(LocalDatabase.patientsKey, records);
  }

  /// يحفظ قائمة المواعيد كاملة بعد أي إضافة أو تغيير للحالة.
  Future<void> saveAppointments(List<Appointment> appointments) {
    final records = appointments.map(_appointmentToMap).toList();
    return _database.writeList(LocalDatabase.appointmentsKey, records);
  }

  /// يقرأ الأطباء المحفوظين، ويعيد null عند أول تشغيل قبل إنشاء القائمة.
  Future<List<Doctor>?> loadDoctors() async {
    final records = await _database.readList(LocalDatabase.doctorsKey);
    return records?.map(Doctor.fromMap).toList();
  }

  /// يحفظ بيانات الأطباء دون تخزين أي تفاصيل خاصة بالواجهة مثل IconData.
  Future<void> saveDoctors(List<Doctor> doctors) {
    final records = doctors.map((doctor) => doctor.toMap()).toList();
    return _database.writeList(LocalDatabase.doctorsKey, records);
  }

  /// يحول سجل Hive إلى نموذج Appointment.
  Appointment _appointmentFromMap(Map<String, dynamic> map) => Appointment(
        patient: map['patient'] as String? ?? '',
        doctor: map['doctor'] as String? ?? '',
        specialty: map['specialty'] as String? ?? '',
        time: map['time'] as String? ?? '',
        status: map['status'] as String? ?? 'انتظار',
      );

  /// يحول نموذج Appointment إلى Map قابل للحفظ محليًا.
  Map<String, dynamic> _appointmentToMap(Appointment appointment) => {
        'patient': appointment.patient,
        'doctor': appointment.doctor,
        'specialty': appointment.specialty,
        'time': appointment.time,
        'status': appointment.status,
      };
}
