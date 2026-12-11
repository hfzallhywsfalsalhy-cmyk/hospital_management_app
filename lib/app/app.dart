import 'package:flutter/material.dart';

import 'app_routes.dart';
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
      // نضع المسارات الآن كمرجع مركزي، وسنربطها بالصفحات عند نقلها.
      initialRoute: AppRoutes.dashboard,
      home: home,
    );
  }
}
