import 'package:flutter/material.dart';

import '../../models/patient.dart';

/// شاشة عرض المرضى المسجلين في التطبيق.
///
/// تستقبل القائمة من الشاشة الأب بعد تحميلها من المستودع المحلي. لا تتعامل
/// هذه الشاشة مباشرة مع Hive؛ فهي مسؤولة عن العرض والبحث وإرسال طلب الإضافة.
class PatientsScreen extends StatelessWidget {
  const PatientsScreen({
    required this.patients,
    required this.search,
    required this.onSearchChanged,
    required this.onAddPatient,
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

  @override
  Widget build(BuildContext context) {
    // نستخدم LayoutBuilder حتى تتغير الهوامش وحجم العنوان على الهاتف.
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
              const _PatientsEmptyState()
            else
              ...filteredPatients.map((patient) => _PatientTile(patient: patient)),
          ],
        );
      },
    );
  }

  /// يحدد هل يحتوي المريض على النص الذي كتبه المستخدم في أحد الحقول المهمة.
  bool _matchesSearch(Patient patient) {
    return patient.name.contains(search) ||
        patient.phone.contains(search) ||
        patient.condition.contains(search);
  }
}

/// حالة تظهر عندما لا توجد نتائج للبحث أو لا توجد بيانات بعد.
class _PatientsEmptyState extends StatelessWidget {
  const _PatientsEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.people_outline, size: 42, color: Colors.grey),
            SizedBox(height: 10),
            Text('لا توجد نتائج مطابقة'),
          ],
        ),
      ),
    );
  }
}

/// بطاقة مريض قابلة لإعادة الاستخدام داخل القائمة.
class _PatientTile extends StatelessWidget {
  const _PatientTile({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    // نستخدم أول حرف من الاسم كصورة مؤقتة إلى أن نضيف صور المرضى لاحقًا.
    final firstLetter = patient.name.isEmpty ? '?' : patient.name.substring(0, 1);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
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
        subtitle: Text(
          '${patient.condition} • ${patient.age} سنة\n${patient.phone}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_left, color: Colors.grey),
      ),
    );
  }
}
