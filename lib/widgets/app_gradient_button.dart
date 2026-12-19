import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// زر رئيسي بتدرج لوني أزرق-فيروزي أنيق للإجراءات الأساسية في التطبيق.
class AppGradientButton extends StatelessWidget {
  const AppGradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.gradient,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || isLoading;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      child: Ink(
        decoration: BoxDecoration(
          gradient: disabled ? null : (gradient ?? AppTheme.primaryGradient),
          color: disabled ? AppTheme.borderColor : null,
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          boxShadow: disabled ? null : AppTheme.softShadow,
        ),
        child: InkWell(
          onTap: disabled ? null : onPressed,
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                else ...[
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 19),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
