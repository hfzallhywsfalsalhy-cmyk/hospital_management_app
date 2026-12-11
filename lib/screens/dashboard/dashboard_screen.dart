import 'package:flutter/material.dart';

import '../../models/appointment.dart';

/// شاشة لوحة التحكم الرئيسية.
///
/// تستقبل البيانات من الشاشة الأب، ولا تقرأ قاعدة البيانات بنفسها. هذا يجعل
/// مسؤولية الشاشة واضحة: عرض البيانات والتنقل فقط، بينما تبقى إدارة البيانات
/// والحفظ داخل `HospitalShell` و`HospitalRepository` في هذه المرحلة.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.patientCount,
    required this.appointmentCount,
    required this.appointments,
    required this.onNavigate,
    super.key,
  });

  /// عدد المرضى الذي يظهر في بطاقة الإحصائيات.
  final int patientCount;

  /// عدد المواعيد الذي يظهر في بطاقة الإحصائيات.
  final int appointmentCount;

  /// قائمة المواعيد التي نعرض أول ثلاثة منها في اللوحة.
  final List<Appointment> appointments;

  /// يطلب من الشاشة الأب الانتقال إلى قسم معين.
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        _WelcomeCard(onManagePatients: () => onNavigate(1)),
        const SizedBox(height: 24),
        const Text(
          'ملخص اليوم',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _StatisticsSection(
          patientCount: patientCount,
          appointmentCount: appointmentCount,
        ),
        const SizedBox(height: 26),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'مواعيد اليوم',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => onNavigate(3),
              child: const Text('عرض الكل'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...appointments
            .take(3)
            .map((appointment) => _DashboardAppointmentTile(appointment: appointment)),
        const SizedBox(height: 22),
        const Text(
          'إجراءات سريعة',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.person_add_alt_1,
                label: 'إضافة مريض',
                onTap: () => onNavigate(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAction(
                icon: Icons.add_circle_outline,
                label: 'حجز موعد',
                onTap: () => onNavigate(3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// بطاقة الترحيب التي تظهر في أعلى لوحة التحكم.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.onManagePatients});

  final VoidCallback onManagePatients;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF087F8C), Color(0xFF0B5961)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'مرحباً بك، مدير النظام',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تابع سير العمل في المستشفى بسهولة اليوم',
                  style: TextStyle(color: Colors.white.withOpacity(.82)),
                ),
                const SizedBox(height: 18),
                FilledButton.tonal(
                  onPressed: onManagePatients,
                  style: FilledButton.styleFrom(
                    foregroundColor: const Color(0xFF087F8C),
                    backgroundColor: Colors.white,
                  ),
                  child: const Text('إدارة المرضى'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(
            Icons.local_hospital_rounded,
            color: Colors.white70,
            size: 68,
          ),
        ],
      ),
    );
  }
}

/// يجمع بطاقات الأرقام في مكان واحد حتى تبقى بنية لوحة التحكم واضحة.
class _StatisticsSection extends StatelessWidget {
  const _StatisticsSection({
    required this.patientCount,
    required this.appointmentCount,
  });

  final int patientCount;
  final int appointmentCount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _StatisticsCard(
          title: 'إجمالي المرضى',
          value: '$patientCount',
          icon: Icons.people,
          color: const Color(0xFF087F8C),
        ),
        _StatisticsCard(
          title: 'مواعيد اليوم',
          value: '$appointmentCount',
          icon: Icons.calendar_today,
          color: const Color(0xFF6C63FF),
        ),
        const _StatisticsCard(
          title: 'الأطباء المناوبون',
          value: '18',
          icon: Icons.medical_services,
          color: Color(0xFFE58F00),
        ),
        const _StatisticsCard(
          title: 'أسرة متاحة',
          value: '42',
          icon: Icons.bed,
          color: Color(0xFF2A9D8F),
        ),
      ],
    );
  }
}

/// بطاقة صغيرة تعرض رقمًا وإشارة بصرية مرتبطة به.
class _StatisticsCard extends StatelessWidget {
  const _StatisticsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 165,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(.12),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 14),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// يعرض موعدًا مختصرًا داخل لوحة التحكم دون أزرار تعديل.
class _DashboardAppointmentTile extends StatelessWidget {
  const _DashboardAppointmentTile({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE0F2F1),
          child: Icon(Icons.person, color: Color(0xFF087F8C)),
        ),
        title: Text(
          appointment.patient,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${appointment.doctor} • ${appointment.specialty}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              appointment.time,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              appointment.status,
              style: TextStyle(
                fontSize: 12,
                color: appointment.status == 'مؤكد'
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// زر سريع يعيد استخدامه قسم الإجراءات السريعة.
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Text(label),
      ),
    );
  }
}
