/// أسماء المسارات المعروفة داخل التطبيق.
///
/// نستخدم ثوابت بدل كتابة النصوص يدويًا في أكثر من ملف، لتقليل أخطاء
/// الكتابة وتسهيل تغيير مسار أي صفحة لاحقًا.
class AppRoutes {
  AppRoutes._();

  static const String dashboard = '/';
  static const String patients = '/patients';
  static const String appointments = '/appointments';
  static const String doctors = '/doctors';
  static const String reports = '/reports';
  static const String settings = '/settings';
}
