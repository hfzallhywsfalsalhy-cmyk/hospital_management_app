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
}
