import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient.dart';

/// خدمة التعامل مع بيانات المرضى في Firebase Firestore.
class FirestorePatientService {
  FirestorePatientService({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _instance => _firestore ?? FirebaseFirestore.instance;

  /// مرجع مجموعة المرضى في Firestore.
  CollectionReference<Map<String, dynamic>> get _patientsCollection =>
      _instance.collection('patients');

  /// حفظ مريض باستخدام معرّفه الثابت لمنع تكرار السجلات.
  Future<void> savePatient(Patient patient) async {
    if (patient.id.isEmpty) {
      throw ArgumentError('لا يمكن حفظ مريض دون معرّف.');
    }

    await _patientsCollection.doc(patient.id).set(patient.toMap());
  }

  /// حفظ مجموعة مرضى دفعة واحدة باستخدام WriteBatch.
  Future<void> savePatients(List<Patient> patients) async {
    if (patients.isEmpty) return;

    final batch = _instance.batch();
    for (final patient in patients) {
      if (patient.id.isEmpty) continue;
      batch.set(_patientsCollection.doc(patient.id), patient.toMap());
    }
    await batch.commit();
  }

  /// جلب جميع المرضى من Firestore.
  Future<List<Patient>> loadPatients() async {
    final snapshot = await _patientsCollection.get();

    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] = doc.id;
      return Patient.fromMap(data);
    }).toList();
  }

  /// حذف مريض باستخدام معرّفه.
  Future<void> deletePatient(String patientId) async {
    if (patientId.isEmpty) {
      throw ArgumentError('معرّف المريض غير صالح.');
    }

    await _patientsCollection.doc(patientId).delete();
  }
}
