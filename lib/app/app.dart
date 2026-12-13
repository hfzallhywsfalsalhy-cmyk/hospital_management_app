import 'package:flutter/material.dart';

import 'app_theme.dart';

/// الغلاف العام لتطبيق إدارة المستشفى.
///
/// يستقبل الصفحة الابتدائية من `main.dart` في هذه المرحلة. لاحقًا، عندما
/// ننقل الصفحات إلى مجلد `screens`، ستصبح المسارات المعرفة في `AppRoutes`
/// مسؤولة عن فتح كل صفحة بدل تمرير الصفحة من نقطة التشغيل.
class HospitalApp extends StatelessWidget {
  const HospitalApp({required this.home, super.key});

  /// الصفحة التي تظهر بعد تشغيل التطبيق.
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مستشفى الشفاء',
      theme: AppTheme.light(),
      // نستخدم الصفحة التي يمررها الاختبار أو نقطة التشغيل مباشرة.
      // لا نخلط بين `home` و`initialRoute` حتى لا تتجاهل MaterialApp الصفحة.
      home: home,
    );
  }
}
