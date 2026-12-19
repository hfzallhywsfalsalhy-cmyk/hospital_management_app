import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_fade_slide.dart';
import '../../widgets/app_status_badge.dart';
import '../../widgets/medical_background.dart';

/// شاشة الإعدادات وإدارة المزامنة السحابية وحساب المستخدم.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    required this.firebaseEnabled,
    required this.isSyncing,
    required this.onSyncNow,
    required this.onLogout,
    this.userEmail,
    super.key,
  });

  final bool firebaseEnabled;
  final bool isSyncing;
  final VoidCallback onSyncNow;
  final VoidCallback onLogout;
  final String? userEmail;

  @override
  Widget build(BuildContext context) {
    return MedicalBackground(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 680;
          final horizontalPadding = isCompact ? 16.0 : 28.0;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isCompact ? 16 : 24,
              horizontalPadding,
              36,
            ),
            children: [
              Text(
                'الإعدادات',
                style: TextStyle(
                  fontSize: isCompact ? 23 : 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDarkColor,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'إدارة المزامنة السحابية وحالة التخزين وحساب الدخول',
                style: TextStyle(
                  color: AppTheme.textMutedColor,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 22),
              AppFadeSlide(
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.local_hospital_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'مستشفى الشفاء',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textDarkColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              userEmail ?? 'وضع التشغيل المحلي',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textMutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppStatusBadge(
                        label: firebaseEnabled ? 'متصل' : 'محلي',
                        color: firebaseEnabled
                            ? AppTheme.medicalGreenColor
                            : AppTheme.warningColor,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AppFadeSlide(
                delayMs: 70,
                child: AppCard(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: AppTheme.turquoiseColor
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.cloud_sync_outlined,
                            color: AppTheme.turquoiseColor,
                          ),
                        ),
                        title: const Text(
                          'مزامنة المرضى مع Firestore',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          firebaseEnabled
                              ? 'دمج السجلات المحلية مع السحابة بأمان'
                              : 'المزامنة السحابية مفعلة على Android فقط حالياً',
                        ),
                        trailing: firebaseEnabled
                            ? (isSyncing
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.3,
                                    ),
                                  )
                                : FilledButton.tonal(
                                    onPressed: onSyncNow,
                                    child: const Text('مزامنة'),
                                  ))
                            : null,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: AppTheme.medicalBlueColor
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.storage_rounded,
                            color: AppTheme.medicalBlueColor,
                          ),
                        ),
                        title: const Text(
                          'التخزين المحلي (Hive)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'البيانات محفوظة تلقائياً للعمل دون انقطاع الإنترنت',
                        ),
                        trailing: const AppStatusBadge(
                          label: 'نشط',
                          color: AppTheme.medicalGreenColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (firebaseEnabled) ...[
                const SizedBox(height: 12),
                AppFadeSlide(
                  delayMs: 120,
                  child: AppCard(
                    padding: const EdgeInsets.all(6),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppTheme.coralColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: AppTheme.coralColor,
                        ),
                      ),
                      title: const Text(
                        'تسجيل الخروج',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.coralColor,
                        ),
                      ),
                      subtitle: const Text('إنهاء الجلسة الحالية بأمان'),
                      onTap: onLogout,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
