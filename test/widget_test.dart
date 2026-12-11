import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_management_app/app/app.dart';
import 'package:hospital_management_app/data/local_database.dart';
import 'package:hospital_management_app/main.dart';

void main() {
  setUpAll(() async {
    // الاختبار لا يمر عبر main()، لذلك نهيئ Hive يدويًا قبل إنشاء الشاشة.
    WidgetsFlutterBinding.ensureInitialized();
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
    await tester.pumpAndSettle();
    expect(find.text('مستشفى الشفاء'), findsWidgets);
  });
}
