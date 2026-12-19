/// يمثل بيانات مريض واحدة داخل التطبيق.
///
/// هذا الكلاس يحمل بيانات المريض لاستخدامها في الواجهة
/// وقاعدة البيانات المحلية والسحابية.
class Patient {
  final String id;
  final String name;
  final String phone;
  final String condition;
  final int age;
  final String gender;

  const Patient({
    this.id = '',
    required this.name,
    required this.phone,
    required this.condition,
    required this.age,
    required this.gender,
  });

  /// إنشاء مريض من سجل Map قادم من Hive أو Firestore.
  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      condition: map['condition'] as String? ?? 'غير محدد',
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: map['gender'] as String? ?? 'غير محدد',
    );
  }

  /// تحويل بيانات المريض إلى Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'condition': condition,
      'age': age,
      'gender': gender,
    };
  }

  /// إنشاء نسخة معدلة من بيانات المريض.
  Patient copyWith({
    String? id,
    String? name,
    String? phone,
    String? condition,
    int? age,
    String? gender,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      condition: condition ?? this.condition,
      age: age ?? this.age,
      gender: gender ?? this.gender,
    );
  }
}
