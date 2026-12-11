import '../models/appointment.dart';
import '../models/patient.dart';
import 'local_database.dart';

/// طبقة وسيطة بين الواجهات وقاعدة البيانات المحلية.
///
/// الواجهة تتعامل مع `Patient` و`Appointment` فقط، ولا تحتاج إلى معرفة
/// أن التخزين يتم باستخدام Hive أو أن البيانات تحفظ على شكل Map. هذا الفصل
/// يجعل تغيير قاعدة البيانات لاحقًا أسهل، مثل الانتقال إلى SQLite أو Firebase.
class HospitalRepository {
  HospitalRepository({LocalDatabase? database})
      : _database = database ?? LocalDatabase.instance;

  final LocalDatabase _database;

  /// يقرأ المرضى المحفوظين، ويعيد null إذا كان هذا أول تشغيل للتطبيق.
  Future<List<Patient>?> loadPatients() async {
    final records = await _database.readList('patients');
    return records?.map(_patientFromMap).toList();
  }

  /// يقرأ المواعيد المحفوظة، ويعيد null إذا لم توجد بيانات سابقة.
  Future<List<Appointment>?> loadAppointments() async {
    final records = await _database.readList('appointments');
    return records?.map(_appointmentFromMap).toList();
  }

  /// يحفظ قائمة المرضى كاملة بعد أي إضافة أو تعديل.
  Future<void> savePatients(List<Patient> patients) {
    final records = patients.map(_patientToMap).toList();
    return _database.writeList('patients', records);
  }

  /// يحفظ قائمة المواعيد كاملة بعد أي إضافة أو تغيير للحالة.
  Future<void> saveAppointments(List<Appointment> appointments) {
    final records = appointments.map(_appointmentToMap).toList();
    return _database.writeList('appointments', records);
  }

  /// يحول سجل Hive إلى نموذج Patient مع قيم افتراضية للبيانات الناقصة.
  Patient _patientFromMap(Map<String, dynamic> map) => Patient(
        name: map['name'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        condition: map['condition'] as String? ?? 'غير محدد',
        age: (map['age'] as num?)?.toInt() ?? 0,
        gender: map['gender'] as String? ?? 'غير محدد',
      );

  /// يحول نموذج Patient إلى Map يمكن لـ Hive تخزينه.
  Map<String, dynamic> _patientToMap(Patient patient) => {
        'name': patient.name,
        'phone': patient.phone,
        'condition': patient.condition,
        'age': patient.age,
        'gender': patient.gender,
      };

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
