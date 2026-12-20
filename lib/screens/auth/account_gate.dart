import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/account_service.dart';
import '../../services/auth_service.dart';

/// بوابة الصلاحيات التي تمنع الحسابات غير المعتمدة من دخول لوحة التطبيق.
class AccountGate extends StatelessWidget {
  const AccountGate({
    required this.home,
    this.doctorHome,
    this.patientHome,
    super.key,
  });

  final Widget home;
  final Widget? doctorHome;
  final Widget? patientHome;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: AccountService().watchCurrentProfile(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _GateMessage(
            icon: Icons.sync_rounded,
            title: 'جارٍ التحقق من حالة الحساب',
            message: 'نجهز لك المساحة المناسبة حسب صلاحياتك.',
            showLogout: false,
          );
        }

        final profile = snapshot.data;
        if (profile == null) {
          return const _GateMessage(
            icon: Icons.person_off_outlined,
            title: 'بيانات الحساب غير مكتملة',
            message: 'لم يتم العثور على ملف المستخدم في قاعدة البيانات.',
          );
        }

        switch (profile.status) {
          case AccountStatus.approved:
            switch (profile.role) {
              case UserRole.owner:
                return home;
              case UserRole.doctor:
                return doctorHome ?? home;
              case UserRole.patient:
                return patientHome ?? home;
            }
          case AccountStatus.pending:
            return _GateMessage(
              icon: Icons.hourglass_top_rounded,
              title: 'طلبك قيد المراجعة',
              message:
                  'تم استلام طلب التسجيل بنجاح. سيظهر التطبيق بعد موافقة مسؤول النظام.',
            );
          case AccountStatus.rejected:
            return _GateMessage(
              icon: Icons.cancel_outlined,
              title: 'تم رفض طلب التسجيل',
              message: profile.rejectionReason.isEmpty
                  ? 'يرجى التواصل مع مسؤول النظام لمعرفة التفاصيل.'
                  : profile.rejectionReason,
            );
          case AccountStatus.suspended:
            return const _GateMessage(
              icon: Icons.block_outlined,
              title: 'الحساب موقوف',
              message: 'تم إيقاف الحساب مؤقتًا من قبل مسؤول النظام.',
            );
        }
      },
    );
  }
}

/// شاشة موحدة لعرض حالات الحساب قبل السماح بالدخول.
class _GateMessage extends StatelessWidget {
  const _GateMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.showLogout = true,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool showLogout;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 64, color: AppTheme.primaryColor),
                      const SizedBox(height: 18),
                      Text(title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 23, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Text(message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(height: 1.6)),
                      if (showLogout) ...[
                        const SizedBox(height: 24),
                        OutlinedButton.icon(
                          onPressed: () => AuthService().logout(),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('تسجيل الخروج'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
