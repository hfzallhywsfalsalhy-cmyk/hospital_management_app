import 'package:flutter/material.dart';

import '../../models/doctor.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';

/// شاشة عرض الأطباء والتخصصات وحالة كل طبيب.
///
/// تستقبل القائمة من الخارج وتعيد طلبات الإضافة والتعديل والحذف إلى الشاشة
/// الأب، لذلك تبقى الواجهة منفصلة عن Hive ومصدر البيانات.
class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({
    required this.doctors,
    required this.onAddDoctor,
    required this.onEditDoctor,
    required this.onDeleteDoctor,
    super.key,
  });

  final List<Doctor> doctors;
  final VoidCallback onAddDoctor;
  final ValueChanged<Doctor> onEditDoctor;
  final ValueChanged<Doctor> onDeleteDoctor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;

        return ListView(
          padding: EdgeInsets.fromLTRB(
            isCompact ? 16 : 20,
            isCompact ? 16 : 20,
            isCompact ? 16 : 20,
            70,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onAddDoctor,
                  tooltip: 'إضافة طبيب',
                  icon: const Icon(Icons.person_add_alt_1),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (doctors.isEmpty)
              const EmptyState(
                message: 'لا توجد بيانات للأطباء',
                icon: Icons.medical_services_outlined,
              )
            else
              ...doctors.map(
                (doctor) => _DoctorTile(
                  doctor: doctor,
                  onEdit: () => onEditDoctor(doctor),
                  onDelete: () => onDeleteDoctor(doctor),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// بطاقة طبيب تعرض الاسم والتخصص والحالة الحالية وإجراءات الإدارة.
class _DoctorTile extends StatelessWidget {
  const _DoctorTile({
    required this.doctor,
    required this.onEdit,
    required this.onDelete,
  });

  final Doctor doctor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isAvailable = doctor.status == 'متاحة';

    return AppCard(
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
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
            PopupMenuButton<String>(
              tooltip: 'إجراءات الطبيب',
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('تعديل الطبيب')),
                PopupMenuItem(value: 'delete', child: Text('حذف الطبيب')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
