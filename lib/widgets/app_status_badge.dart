import 'package:flutter/material.dart';

/// شارة حالة أنيقة لعرض حالة الموعد أو الطبيب بألوان واضحة ومتناسقة.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    required this.label,
    required this.color,
    this.icon,
    this.showDot = true,
    super.key,
  });

  /// النص المعروض داخل الشارة.
  final String label;

  /// اللون المميز للحالة.
  final Color color;

  /// أيقونة اختيارية بدلاً من النقطة الدائرية.
  final IconData? icon;

  /// يظهر نقطة ملونة صغيرة بجانب النص عند عدم تمرير أيقونة.
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ] else if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
