import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// حالة فارغة موحدة تظهر عندما لا توجد بيانات لعرضها مع رسمة طبية اختيارية.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.description,
    this.useIllustration = false,
    this.action,
    super.key,
  });

  /// الرسالة الأساسية التي يراها المستخدم.
  final String message;

  /// الرمز البديل الذي يوضح نوع الحالة بصريًا.
  final IconData icon;

  /// وصف إضافي اختياري أسفل الرسالة.
  final String? description;

  /// عند التفعيل يعرض الرسمة الطبية من الأصول مع بديل آمن عند تعذر التحميل.
  final bool useIllustration;

  /// زر إجراء اختياري مثل "إضافة مريض".
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (useIllustration)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/medical_illustration.jpg',
                  width: 140,
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildIconFallback(),
                ),
              )
            else
              _buildIconFallback(),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDarkColor,
              ),
            ),
            if (description != null) ...[
              const SizedBox(height: 6),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textMutedColor,
                  fontSize: 13.5,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 18),
              action!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIconFallback() {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: AppTheme.medicalBlueColor.withValues(alpha: 0.10),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 34, color: AppTheme.medicalBlueColor),
    );
  }
}
