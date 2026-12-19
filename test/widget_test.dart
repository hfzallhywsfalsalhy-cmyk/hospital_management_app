import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_management_app/app/app.dart';

void main() {
  testWidgets('يعرض غلاف التطبيق الصفحة الرئيسية عندما يكون المستخدم مسجلاً',
      (tester) async {
    // نحقن بث مصادقة تجريبي حتى يبقى اختبار الغلاف مستقلًا عن Firebase.
    await tester.pumpWidget(
      HospitalApp(
        authStateChanges: Stream<Object?>.value(Object()),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(title: const Text('مستشفى الشفاء')),
            body: const Text('اختبار الواجهة'),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('مستشفى الشفاء'), findsOneWidget);
    expect(find.text('اختبار الواجهة'), findsOneWidget);
  });

  testWidgets('يعرض شاشة تسجيل الدخول عندما لا يكون المستخدم مسجلاً',
      (tester) async {
    await tester.pumpWidget(
      HospitalApp(
        authStateChanges: Stream<Object?>.value(null),
        unauthenticatedHome: const Scaffold(
          body: Center(child: Text('شاشة تسجيل الدخول التجريبية')),
        ),
        home: const Scaffold(body: Text('الصفحة الرئيسية')),
      ),
    );
    await tester.pump();

    expect(find.text('شاشة تسجيل الدخول التجريبية'), findsOneWidget);
    expect(find.text('الصفحة الرئيسية'), findsNothing);
  });

  testWidgets('يتجاوز تسجيل الدخول عندما تكون requireAuth معطلة',
      (tester) async {
    await tester.pumpWidget(
      const HospitalApp(
        requireAuth: false,
        home: Scaffold(body: Text('وضع محلي بدون Firebase')),
      ),
    );

    expect(find.text('وضع محلي بدون Firebase'), findsOneWidget);
  });
}
