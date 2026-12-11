import 'package:flutter/material.dart';

/// يحتوي على إعدادات التصميم العامة للتطبيق.
///
/// وضع الثيم في ملف مستقل يمنع تكرار الألوان وأحجام الحواف داخل الصفحات.
/// وعندما نريد تغيير الهوية البصرية لاحقًا، نعدل هذا الملف بدل البحث داخل
/// جميع ملفات الواجهات.
class AppTheme {
  AppTheme._();

  /// اللون الرئيسي المستخدم في الأزرار والعناوين والعناصر الطبية.
  static const Color primaryColor = Color(0xFF087F8C);

  /// لون خلفية الصفحات في الوضع الفاتح.
  static const Color pageBackgroundColor = Color(0xFFF4F7FA);

  /// ينشئ ThemeData الموحد للتطبيق.
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: pageBackgroundColor,
      fontFamily: 'Arial',
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF7F9FB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }
}
