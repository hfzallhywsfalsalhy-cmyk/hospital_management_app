import 'package:flutter/material.dart';

import '../app/app_theme.dart';

/// واجهة تحميل موحدة بهوية مستشفى الشفاء تظهر أثناء قراءة البيانات.
class LoadingView extends StatelessWidget {
  const LoadingView({this.message = 'جارٍ تحميل البيانات...', super.key});

  /// الرسالة الاختيارية التي تظهر أسفل مؤشر التحميل.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              shape: BoxShape.circle,
              boxShadow: AppTheme.softShadow,
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: const CircularProgressIndicator(
              strokeWidth: 3,
              color: AppTheme.medicalBlueColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              color: AppTheme.textMutedColor,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
