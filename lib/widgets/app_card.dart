import 'package:flutter/material.dart';

/// بطاقة مشتركة لتوحيد الشكل والمسافات بين أجزاء التطبيق.
///
/// استخدام مكون واحد للبطاقات يجعل تعديل الحواف أو اللون أو الظل لاحقًا
/// أسهل، لأن التغيير سيكون في هذا الملف بدل تكراره في كل شاشة.
class AppCard extends StatelessWidget {
  const AppCard({required this.child, this.padding, this.margin, super.key});

  /// المحتوى الداخلي الذي يظهر داخل البطاقة.
  final Widget child;

  /// المسافة بين حدود البطاقة ومحتواها.
  final EdgeInsetsGeometry? padding;

  /// المسافة الخارجية بين البطاقة والعناصر المحيطة بها.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin ?? const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: child,
      ),
    );
  }
}
