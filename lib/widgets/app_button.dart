import 'package:flutter/material.dart';

/// زر رئيسي مشترك للإجراءات المهمة مثل الحفظ والحجز.
///
/// يوحد اللون والارتفاع ونمط النص، ويقبل حالة تحميل حتى لا يضغط المستخدم
/// الزر عدة مرات أثناء تنفيذ عملية الحفظ المحلية.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);

    if (icon == null) {
      return FilledButton(onPressed: isLoading ? null : onPressed, child: child);
    }

    return FilledButton.icon(
      onPressed: isLoading ? null : onPressed,
      icon: Icon(icon),
      label: child,
    );
  }
}
