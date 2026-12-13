import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_management_app/app/app.dart';

void main() {
  testWidgets('يعرض غلاف التطبيق الصفحة التي يمررها له المشغل', (tester) async {
    // نختبر HospitalApp وحده دون Hive حتى يبقى اختبار الغلاف سريعًا وحتميًا.
    await tester.pumpWidget(const HospitalApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: Text('مستشفى الشفاء')),
          body: Text('اختبار الواجهة'),
        ),
      ),
    ));

    expect(find.text('مستشفى الشفاء'), findsOneWidget);
    expect(find.text('اختبار الواجهة'), findsOneWidget);
  });
}
