import 'package:flutter/material.dart';

/// حالة فارغة موحدة تظهر عندما لا توجد بيانات لعرضها.
///
/// نستخدمها بدل كتابة Column متكرر داخل كل شاشة، مع السماح بتغيير العنوان
/// والرمز والوصف حسب نوع البيانات المفقودة.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.description,
    super.key,
  });

  /// الرسالة الأساسية التي يراها المستخدم.
  final String message;

  /// الرمز الذي يوضح نوع الحالة بصريًا.
  final IconData icon;

  /// وصف إضافي اختياري أسفل الرسالة.
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 42, color: Colors.grey),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            if (description != null) ...[
              const SizedBox(height: 6),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
