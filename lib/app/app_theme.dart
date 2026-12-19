import 'package:flutter/material.dart';

/// الهوية البصرية ونظام التصميم العام لتطبيق مستشفى الشفاء.
///
/// يجمع هذا الملف جميع الألوان والتدرجات وأحجام الحواف وثيمات مكونات
/// Material 3 في مكان واحد لضمان تناسق التصميم في جميع الشاشات والمنصات.
class AppTheme {
  AppTheme._();

  // الألوان الأساسية للهوية الطبية
  static const Color navyColor = Color(0xFF16324F);
  static const Color medicalBlueColor = Color(0xFF0B6E99);
  static const Color turquoiseColor = Color(0xFF19B8C5);
  static const Color cyanColor = turquoiseColor;
  static const Color tealColor = turquoiseColor;
  static const Color medicalGreenColor = Color(0xFF23B26D);
  static const Color coralColor = Color(0xFFFF715B);
  static const Color warmYellowColor = Color(0xFFFFC857);

  // ألوان الخلفيات والأسطح والنصوص
  static const Color pageBackgroundColor = Color(0xFFF3F8FC);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color surfaceSoftColor = Color(0xFFEDF5FB);
  static const Color borderColor = Color(0xFFDCE7F2);
  static const Color textDarkColor = Color(0xFF16324F);
  static const Color textMutedColor = Color(0xFF718096);

  // ألوان الحالات
  static const Color successColor = medicalGreenColor;
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = coralColor;

  /// اللون الرئيسي للتطبيق (مُبقى للتوافق مع الشاشات الحالية).
  static const Color primaryColor = medicalBlueColor;

  /// التدرج الرئيسي للأزرار والعناصر البارزة.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [
      Color(0xFF0B6E99),
      Color(0xFF19B8C5),
    ],
  );

  /// تدرج الهوية الطبية المستخدم فوق صورة الـ Hero Header.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      Color(0xFF16324F),
      Color(0xFF0B6E99),
      Color(0xFF19B8C5),
    ],
  );

  /// تدرج شفاف فوق صورة الـ Hero لضمان وضوح النص العربي.
  static const LinearGradient heroOverlayGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [
      Color(0xE816324F),
      Color(0xCC0B6E99),
      Color(0x6619B8C5),
    ],
  );

  /// تدرج الشريط الجانبي الكحلي الأنيق لسطح المكتب والأجهزة اللوحية.
  static const LinearGradient sidebarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF16324F),
      Color(0xFF0E3F63),
    ],
  );

  /// ظل خفيف ومريح للعين يُستخدم مع البطاقات.
  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: navyColor.withValues(alpha: 0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  /// ظل أعمق قليلاً عند مرور المؤشر (Hover) على سطح المكتب.
  static List<BoxShadow> get hoverShadow => [
        BoxShadow(
          color: medicalBlueColor.withValues(alpha: 0.14),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ];

  /// حواف موحدة للأزرار والحقول والبطاقات.
  static const double cardRadius = 20;
  static const double controlRadius = 16;
  static const double dialogRadius = 24;

  /// ينشئ ThemeData الموحد بنمط Material 3 مع دعم كامل للعربية.
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: medicalBlueColor,
      primary: medicalBlueColor,
      secondary: turquoiseColor,
      tertiary: coralColor,
      error: errorColor,
      surface: surfaceColor,
      brightness: Brightness.light,
    );

    final baseTextTheme = ThemeData.light().textTheme.apply(
          fontFamily: 'Cairo',
          fontFamilyFallback: const ['Tajawal', 'Arial', 'sans-serif'],
          bodyColor: textDarkColor,
          displayColor: textDarkColor,
        );

    final textTheme = baseTextTheme.copyWith(
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: textDarkColor,
        height: 1.25,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: textDarkColor,
        height: 1.3,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: textDarkColor,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: textDarkColor,
      ),
      titleSmall: baseTextTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: textDarkColor,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 15,
        color: textDarkColor,
        height: 1.45,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        color: textDarkColor,
        height: 1.45,
      ),
      bodySmall: baseTextTheme.bodySmall?.copyWith(
        fontSize: 12.5,
        color: textMutedColor,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pageBackgroundColor,
      fontFamily: 'Cairo',
      fontFamilyFallback: const ['Tajawal', 'Arial', 'sans-serif'],
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textDarkColor,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: borderColor, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceSoftColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: const TextStyle(color: textMutedColor, fontSize: 14),
        hintStyle: const TextStyle(color: textMutedColor, fontSize: 14),
        prefixIconColor: medicalBlueColor,
        suffixIconColor: textMutedColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: medicalBlueColor, width: 1.7),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: errorColor, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: errorColor, width: 1.7),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: medicalBlueColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: medicalBlueColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navyColor,
          side: const BorderSide(color: borderColor, width: 1.3),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: medicalBlueColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        elevation: 4,
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: turquoiseColor.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? medicalBlueColor : textMutedColor,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? medicalBlueColor : textMutedColor,
            size: 23,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceColor,
        selectedColor: turquoiseColor.withValues(alpha: 0.16),
        side: const BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textDarkColor,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: medicalBlueColor,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dialogRadius),
        ),
        titleTextStyle: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: textDarkColor,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: navyColor,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: turquoiseColor,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 24,
      ),
    );
  }

  /// يعيد اللون المناسب لحالة الموعد.
  static Color appointmentStatusColor(String status) {
    switch (status) {
      case 'مؤكد':
        return successColor;
      case 'انتظار':
        return warningColor;
      case 'مكتمل':
        return medicalBlueColor;
      case 'ملغي':
        return coralColor;
      default:
        return textMutedColor;
    }
  }

  /// يعيد اللون المناسب لحالة الطبيب.
  static Color doctorStatusColor(String status) {
    switch (status) {
      case 'متاح':
      case 'متاحة':
        return successColor;
      case 'في العيادة':
      case 'في عيادته':
        return medicalBlueColor;
      case 'في إجازة':
        return coralColor;
      default:
        return textMutedColor;
    }
  }
}
