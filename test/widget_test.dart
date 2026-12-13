import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_management_app/app/app.dart';
import 'package:hospital_management_app/data/local_database.dart';
import 'package:hospital_management_app/main.dart';

void main() {
  setUpAll(() async {
    WidgetsFlutterBinding.ensureInitialized();
    // يوفر مسارًا وهميًا حتى يعمل Hive في اختبار Flutter دون منصة Android أو سطح مكتب.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async {
        if (call.method == 'getApplicationDocumentsDirectory') {
          return '/tmp/hospital_management_app_test';
        }
        return null;
      },
    );
    // الاختبار لا يمر عبر main()، لذلك نهيئ Hive يدويًا قبل إنشاء الشاشة.
    await LocalDatabase.instance.init();
  });

  testWidgets('يعرض اسم المستشفى', (tester) async {
    // نمرر الصفحة الابتدائية يدويًا لأن غلاف التطبيق أصبح في مجلد app.
    await tester.pumpWidget(const HospitalApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HospitalShell(),
      ),
    ));
    // ننتظر دورة تحميل البيانات فقط بدل pumpAndSettle الذي قد ينتظر
    // مؤشر التحميل المتحرك إلى ما لا نهاية داخل بيئة الاختبار.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('مستشفى الشفاء'), findsWidgets);
  });
}
