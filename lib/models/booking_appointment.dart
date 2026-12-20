import 'package:cloud_firestore/cloud_firestore.dart';

/// حالات طلب الموعد داخل دورة الحجز.
enum BookingStatus {
  pending,
  confirmed,
  completed,
  cancelled,
  rejected,
}

/// يمثل موعدًا سحابيًا مرتبطًا بمريض وطبيب بواسطة المعرّف، لا بالاسم فقط.
class BookingAppointment {
  const BookingAppointment({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.patientName,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.status,
    this.notes = '',
    this.createdAt,
  });

  final String id;
  final String patientId;
  final String doctorId;
  final String patientName;
  final String doctorName;
  final String specialty;
  final DateTime date;
  final String time;
  final BookingStatus status;
  final String notes;
  final DateTime? createdAt;

  /// يحول النص القادم من Firestore إلى حالة آمنة.
  static BookingStatus statusFromString(String? value) {
    return BookingStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => BookingStatus.pending,
    );
  }

  /// ينشئ موعدًا من سجل Firestore.
  factory BookingAppointment.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    DateTime readDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
    }

    DateTime? readOptionalDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return BookingAppointment(
      id: documentId ?? map['id'] as String? ?? '',
      patientId: map['patientId'] as String? ?? '',
      doctorId: map['doctorId'] as String? ?? '',
      patientName: map['patientName'] as String? ?? '',
      doctorName: map['doctorName'] as String? ?? '',
      specialty: map['specialty'] as String? ?? '',
      date: readDate(map['date']),
      time: map['time'] as String? ?? '',
      status: statusFromString(map['status'] as String?),
      notes: map['notes'] as String? ?? '',
      createdAt: readOptionalDate(map['createdAt']),
    );
  }

  /// يحول الموعد إلى سجل Firestore.
  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'patientName': patientName,
      'doctorName': doctorName,
      'specialty': specialty,
      'date': Timestamp.fromDate(date),
      'time': time,
      'status': status.name,
      'notes': notes,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  /// ينشئ نسخة معدلة من الموعد دون تغيير بقية بياناته.
  BookingAppointment copyWith({
    String? notes,
    BookingStatus? status,
    DateTime? date,
    String? time,
  }) {
    return BookingAppointment(
      id: id,
      patientId: patientId,
      doctorId: doctorId,
      patientName: patientName,
      doctorName: doctorName,
      specialty: specialty,
      date: date ?? this.date,
      time: time ?? this.time,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }
}
