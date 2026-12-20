import 'package:flutter/material.dart';

import 'app_theme.dart';
import '../screens/auth/account_gate.dart';
import '../screens/doctor/doctor_dashboard_screen.dart';
import '../screens/patient/patient_dashboard_screen.dart';
import '../services/auth_service.dart';
import '../screens/auth/login_screen.dart';

/// الغلاف العام لتطبيق إدارة المستشفى.
class HospitalApp extends StatefulWidget {
  const HospitalApp({
    required this.home,
    this.authStateChanges,
    this.requireAuth = true,
    this.unauthenticatedHome,
    super.key,
  });

  /// الصفحة الرئيسية التي تظهر بعد تسجيل الدخول.
  final Widget home;

  /// بث حالة المصادقة (اختياري لتسهيل الاختبارات دون Firebase).
  final Stream<Object?>? authStateChanges;

  /// يحدد ما إذا كان التطبيق يتطلب تسجيل الدخول قبل عرض [home].
  final bool requireAuth;

  /// الشاشة التي تظهر عند عدم تسجيل الدخول.
  final Widget? unauthenticatedHome;

  @override
  State<HospitalApp> createState() => _HospitalAppState();
}

class _HospitalAppState extends State<HospitalApp> {
  Stream<Object?>? _authStream;

  @override
  void initState() {
    super.initState();
    _initAuthStream();
  }

  @override
  void didUpdateWidget(covariant HospitalApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.requireAuth != widget.requireAuth ||
        oldWidget.authStateChanges != widget.authStateChanges) {
      _initAuthStream();
    }
  }

  void _initAuthStream() {
    if (!widget.requireAuth) {
      _authStream = null;
      return;
    }
    _authStream = widget.authStateChanges ?? AuthService().authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مستشفى الشفاء',
      theme: AppTheme.light(),
      home: widget.requireAuth
          ? StreamBuilder<Object?>(
              stream: _authStream,
              builder: (context, snapshot) {
                // انتظار معرفة حالة تسجيل الدخول.
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                // إذا كان المستخدم مسجلاً للدخول نعرض التطبيق.
                if (snapshot.hasData) {
                  return AccountGate(
                    home: widget.home,
                    doctorHome: const DoctorDashboardScreen(),
                    patientHome: const PatientDashboardScreen(),
                  );
                }

                // إذا لم يكن مسجلاً نعرض شاشة تسجيل الدخول.
                return widget.unauthenticatedHome ?? const LoginScreen();
              },
            )
          : widget.home,
    );
  }
}
