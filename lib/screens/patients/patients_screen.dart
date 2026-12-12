import 'package:flutter/material.dart';

import '../../models/patient.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';

/// شاشة عرض المرضى المسجلين في التطبيق.
///
/// تستقبل القائمة من الشاشة الأب بعد تحميلها من المستودع المحلي. لا تتعامل
/// هذه الشاشة مباشرة مع Hive؛ فهي مسؤولة عن العرض والبحث وإرسال طلبات الإضافة
/// والتعديل والحذف إلى الشاشة الأب.
class PatientsScreen extends StatelessWidget {
  const PatientsScreen({
    required this.patients,
    required this.search,
    required this.onSearchChanged,
    required this.onAddPatient,
    required this.onEditPatient,
    required this.onDeletePatient,
    super.key,
  });

  /// القائمة الحالية للمرضى المحملة من التخزين المحلي.
  final List<Patient> patients;

  /// النص الذي كتبه المستخدم في حقل البحث.
  final String search;

  /// يُستدعى عند تغيير نص البحث ليحدث الأب القائمة المعروضة.
  final ValueChanged<String> onSearchChanged;

  /// يفتح نموذج إضافة مريض في الشاشة الأب.
  final VoidCallback onAddPatient;

  /// يفتح نموذج تعديل المريض المحدد في الشاشة الأب.
  final ValueChanged<Patient> onEditPatient;

  /// يطلب من الشاشة الأب حذف المريض بعد تأكيد المستخدم.
  final ValueChanged<Patient> onDeletePatient;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;
        final filteredPatients = patients.where(_matchesSearch).toList();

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إدارة المرضى',
                        style: TextStyle(
                          fontSize: isCompact ? 23 : 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${patients.length} مرضى مسجلون في النظام',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onAddPatient,
                  tooltip: 'إضافة مريض',
                  icon: const Icon(Icons.person_add_alt_1),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              onChanged: onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'ابحث باسم المريض أو رقم الجوال',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 18),
            if (filteredPatients.isEmpty)
              const EmptyState(
                message: 'لا توجد نتائج مطابقة',
                icon: Icons.people_outline,
              )
            else
              ...filteredPatients.map(
                (patient) => _PatientTile(
                  patient: patient,
                  onEdit: () => onEditPatient(patient),
                  onDelete: () => onDeletePatient(patient),
                ),
              ),
          ],
        );
      },
    );
  }

  /// يحدد هل يحتوي المريض على النص الذي كتبه المستخدم في أحد الحقول المهمة.
  bool _matchesSearch(Patient patient) {
    final query = search.trim();
    return patient.name.contains(query) ||
        patient.phone.contains(query) ||
        patient.condition.contains(query);
  }
}

/// بطاقة مريض تعرض بياناته وتوفر إجراءات التعديل والحذف.
class _PatientTile extends StatelessWidget {
  const _PatientTile({
    required this.patient,
    required this.onEdit,
    required this.onDelete,
  });

  final Patient patient;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final firstLetter = patient.name.isEmpty ? '?' : patient.name.substring(0, 1);

    return AppCard(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE0F2F1),
          child: Text(
            firstLetter,
            style: const TextStyle(
              color: Color(0xFF087F8C),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          patient.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${patient.condition} • ${patient.age} سنة\n${patient.phone}'),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          tooltip: 'إجراءات المريض',
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('تعديل البيانات')),
            PopupMenuItem(value: 'delete', child: Text('حذف المريض')),
          ],
        ),
      ),
    );
  }
}
