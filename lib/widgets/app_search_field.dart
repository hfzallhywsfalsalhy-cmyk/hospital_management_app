import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// حقل بحث عصري موحد يدعم المسح السريع ويحترم الهوية الطبية.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    required this.hintText,
    required this.onChanged,
    this.value = '',
    super.key,
  });

  /// النص التوضيحي داخل حقل البحث.
  final String hintText;

  /// دالة التحديث عند كتابة المستخدم.
  final ValueChanged<String> onChanged;

  /// القيمة الحالية للتحكم في ظهور زر المسح.
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        boxShadow: AppTheme.softShadow,
      ),
      child: TextFormField(
        initialValue: value,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          fillColor: AppTheme.surfaceColor,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: value.isNotEmpty
              ? IconButton(
                  tooltip: 'مسح البحث',
                  onPressed: () => onChanged(''),
                  icon: const Icon(Icons.close_rounded, size: 20),
                )
              : null,
        ),
      ),
    );
  }
}
