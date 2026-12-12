import 'package:flutter/material.dart';

import '../../models/doctor.dart';

/// شاشة عرض الأطباء والتخصصات وحالة كل طبيب.
///
/// تستقبل قائمة الأطباء من الخارج حتى تبقى الواجهة منفصلة عن مصدر البيانات.
/// في المرحلة الحالية القائمة تجريبية، وسنربطها بالتخزين المحلي في مرحلة لاحقة.
class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({required this.doctors, super.key});

  final List<Doctor> doctors;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // نغير الهوامش وحجم العنوان حسب مساحة النافذة.
        final isCompact = constraints.maxWidth < 600;

        return ListView(
          padding: EdgeInsets.fromLTRB(
            isCompact ? 16 : 20,
            isCompact ? 16 : 20,
            isCompact ? 16 : 20,
            70,
          ),
          children: [
            Text(
              'الأطباء والعيادات',
              style: TextStyle(
                fontSize: isCompact ? 23 : 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'متابعة حالة الفريق الطبي والتخصصات',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            if (doctors.isEmpty)
              const _DoctorsEmptyState()
            else
              ...doctors.map((doctor) => _DoctorTile(doctor: doctor)),
          ],
        );
      },
    );
  }
}

/// رسالة تظهر إذا لم تُحمّل قائمة الأطباء بعد أو كانت فارغة.
class _DoctorsEmptyState extends StatelessWidget {
  const _DoctorsEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.medical_services_outlined, size: 42, color: Colors.grey),
            SizedBox(height: 10),
            Text('لا توجد بيانات للأطباء'),
          ],
        ),
      ),
    );
  }
}

/// بطاقة طبيب تعرض الاسم والتخصص والحالة الحالية.
class _DoctorTile extends StatelessWidget {
  const _DoctorTile({required this.doctor});

  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final isAvailable = doctor.status == 'متاحة';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFFE0F2F1),
          child: Icon(doctor.icon, color: const Color(0xFF087F8C)),
        ),
        title: Text(
          doctor.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(doctor.specialty),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              doctor.status,
              style: TextStyle(
                color: isAvailable ? Colors.green : Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            const Icon(Icons.chevron_left, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
