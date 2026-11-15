import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_management_app/main.dart';

void main() {
  testWidgets('يعرض اسم المستشفى', (tester) async {
    await tester.pumpWidget(const HospitalApp());
    expect(find.text('مستشفى الشفاء'), findsWidgets);
  });
}
