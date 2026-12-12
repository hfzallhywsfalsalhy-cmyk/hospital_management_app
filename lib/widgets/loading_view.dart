import 'package:flutter/material.dart';

/// واجهة تحميل مشتركة تظهر أثناء قراءة البيانات من التخزين المحلي.
///
/// فصل هذه الواجهة في مكون مستقل يمنع اختلاف رسائل التحميل بين الصفحات
/// ويجعل إضافة نص أو مؤشر مختلف لاحقًا أمرًا بسيطًا.
class LoadingView extends StatelessWidget {
  const LoadingView({this.message = 'جارٍ تحميل البيانات...', super.key});

  /// الرسالة الاختيارية التي تظهر أسفل مؤشر التحميل.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }
}
