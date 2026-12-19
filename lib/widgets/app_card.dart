import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// بطاقة مشتركة لتوحيد الشكل والحواف والظلال بين جميع شاشات التطبيق.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    super.key,
  });

  /// المحتوى الداخلي الذي يظهر داخل البطاقة.
  final Widget child;

  /// المسافة بين حدود البطاقة ومحتواها.
  final EdgeInsetsGeometry? padding;

  /// المسافة الخارجية بين البطاقة والعناصر المحيطة بها.
  final EdgeInsetsGeometry? margin;

  /// إجراء اختياري عند الضغط على البطاقة.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? EdgeInsets.zero,
      child: child,
    );

    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: AppTheme.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                child: content,
              ),
      ),
    );
  }
}
