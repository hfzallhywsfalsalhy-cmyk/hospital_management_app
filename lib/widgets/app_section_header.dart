import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// رأس قسم موحد يظهر فوق القوائم والإحصائيات والإجراءات.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    this.subtitle,
    this.action,
    this.icon,
    super.key,
  });

  /// عنوان القسم الرئيسي.
  final String title;

  /// وصف قصير اختياري أسفل العنوان.
  final String? subtitle;

  /// عنصر إجراء اختياري مثل زر "عرض الكل" أو زر إضافة.
  final Widget? action;

  /// أيقونة اختيارية بجانب العنوان.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.medicalBlueColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppTheme.medicalBlueColor),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDarkColor,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textMutedColor,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}
