import 'package:flutter/material.dart';

/// حركة ظهور ناعمة وخفيفة للبطاقات والعناصر الرئيسية عند فتح الصفحة.
class AppFadeSlide extends StatelessWidget {
  const AppFadeSlide({
    required this.child,
    this.delayMs = 0,
    super.key,
  });

  final Widget child;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    final totalMs = 360 + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, widget) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 14),
            child: widget,
          ),
        );
      },
      child: child,
    );
  }
}
