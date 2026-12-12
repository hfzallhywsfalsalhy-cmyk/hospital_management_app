import 'package:flutter/material.dart';

import '../../models/appointment.dart';
import '../../widgets/app_card.dart';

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
    return LayoutBuilder(
      builder: (context, constraints) {
        // أقل من 600 بكسل يعني غالبًا هاتفًا أو نافذة ضيقة.
        final isCompact = constraints.maxWidth < 600;

        return ListView(
      padding: EdgeInsets.fromLTRB(
        isCompact ? 16 : 20,
        isCompact ? 16 : 22,
        isCompact ? 16 : 20,
        28,
      ),
      children: [
        _WelcomeCard(
          isCompact: isCompact,
          onManagePatients: () => onNavigate(1),
        ),
        const SizedBox(height: 24),
        const Text(
          'ملخص اليوم',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _StatisticsSection(
          patientCount: patientCount,
          appointmentCount: appointmentCount,
          availableWidth: constraints.maxWidth - (isCompact ? 32 : 40),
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
        _QuickActions(isCompact: isCompact, onNavigate: onNavigate),
      ],
        );
      },
    );
  }
}

/// بطاقة الترحيب التي تظهر في أعلى لوحة التحكم.
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.isCompact,
    required this.onManagePatients,
  });

  final bool isCompact;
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
      child: Flex(
        direction: isCompact ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isCompact) _buildContent() else Expanded(child: _buildContent()),
          if (isCompact) const SizedBox(height: 16) else const SizedBox(width: 12),
          const Icon(
            Icons.local_hospital_rounded,
            color: Colors.white70,
            size: 60,
          ),
        ],
      ),
    );
  }

  /// يبني النص والزر داخل بطاقة الترحيب، ويُعاد استخدامه في التخطيطين.
  Widget _buildContent() {
    return Column(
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
    );
  }
}

/// يجمع بطاقات الأرقام في مكان واحد حتى تبقى بنية لوحة التحكم واضحة.
class _StatisticsSection extends StatelessWidget {
  const _StatisticsSection({
    required this.patientCount,
    required this.appointmentCount,
    required this.availableWidth,
  });

  final int patientCount;
  final int appointmentCount;
  final double availableWidth;

  /// يحسب عرض البطاقة حتى يظهر بطاقتان في صف الهاتف وأربع بطاقات تقريبًا
  /// في الصف على الشاشات الواسعة.
  double get _cardWidth {
    if (availableWidth < 600) return (availableWidth - 12) / 2;
    return 165;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _StatisticsCard(
          width: _cardWidth,
          title: 'إجمالي المرضى',
          value: '$patientCount',
          icon: Icons.people,
          color: const Color(0xFF087F8C),
        ),
        _StatisticsCard(
          width: _cardWidth,
          title: 'مواعيد اليوم',
          value: '$appointmentCount',
          icon: Icons.calendar_today,
          color: const Color(0xFF6C63FF),
        ),
        _StatisticsCard(
          width: _cardWidth,
          title: 'الأطباء المناوبون',
          value: '18',
          icon: Icons.medical_services,
          color: Color(0xFFE58F00),
        ),
        _StatisticsCard(
          width: _cardWidth,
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
    required this.width,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final double width;
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AppCard(
        margin: EdgeInsets.zero,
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
    return AppCard(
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

/// يضع الإجراءات السريعة بجانب بعضها على الشاشة الواسعة وفوق بعضها على الهاتف.
class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.isCompact, required this.onNavigate});

  final bool isCompact;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickAction(
        icon: Icons.person_add_alt_1,
        label: 'إضافة مريض',
        onTap: () => onNavigate(1),
      ),
      _QuickAction(
        icon: Icons.add_circle_outline,
        label: 'حجز موعد',
        onTap: () => onNavigate(3),
      ),
    ];

    return Flex(
      direction: isCompact ? Axis.vertical : Axis.horizontal,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isCompact) actions[0] else Expanded(child: actions[0]),
        SizedBox(width: isCompact ? 0 : 12, height: isCompact ? 10 : 0),
        if (isCompact) actions[1] else Expanded(child: actions[1]),
      ],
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
