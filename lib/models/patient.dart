/// يمثل بيانات مريض واحدة داخل التطبيق.
///
/// هذا الكلاس لا يعرف شيئًا عن Flutter أو Hive؛ وظيفته فقط حمل بيانات
/// المريض، حتى نستطيع استخدامه في الواجهة أو قاعدة البيانات أو الاختبارات.
class Patient {
  final String name;
  final String phone;
  final String condition;
  final int age;
  final String gender;

  const Patient({
    required this.name,
    required this.phone,
    required this.condition,
    required this.age,
    required this.gender,
  });

  /// ينشئ مريضًا من سجل Map قادم من Hive.
  ///
  /// نستخدم قيمًا افتراضية عند غياب أي حقل حتى لا يتوقف التطبيق إذا كانت
  /// هناك بيانات قديمة أُنشئت قبل إضافة هذا الحقل.
  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      condition: map['condition'] as String? ?? 'غير محدد',
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: map['gender'] as String? ?? 'غير محدد',
    );
  }

  /// يحول نموذج المريض إلى Map تستطيع قاعدة البيانات المحلية تخزينه.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'condition': condition,
      'age': age,
      'gender': gender,
    };
  }

  /// ينشئ نسخة من المريض مع استبدال الحقول التي يرسلها نموذج التعديل فقط.
  Patient copyWith({
    String? name,
    String? phone,
    String? condition,
    int? age,
    String? gender,
  }) {
    return Patient(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      condition: condition ?? this.condition,
      age: age ?? this.age,
      gender: gender ?? this.gender,
    );
  }
}
