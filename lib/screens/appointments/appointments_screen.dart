import 'package:flutter/material.dart';

import '../../models/appointment.dart';

/// شاشة عرض المواعيد والحجوزات.
///
/// تستقبل المواعيد من `HospitalShell` بعد تحميلها محليًا، وترسل تغيير الحالة
/// إلى الشاشة الأب حتى يتم حفظه عبر `HospitalRepository`.
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({
    required this.appointments,
    required this.filter,
    required this.onFilterChanged,
    required this.onStatusChanged,
    required this.onAddAppointment,
    super.key,
  });

  final List<Appointment> appointments;
  final String filter;
  final ValueChanged<String> onFilterChanged;
  final void Function(Appointment appointment, String status) onStatusChanged;
  final VoidCallback onAddAppointment;

  @override
  Widget build(BuildContext context) {
    final filteredAppointments = filter == 'الكل'
        ? appointments
        : appointments.where((appointment) => appointment.status == filter).toList();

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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المواعيد والحجوزات',
                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 6),
                      Text('إدارة مواعيد المرضى وحالات الحجز'),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onAddAppointment,
                  tooltip: 'حجز موعد جديد',
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['الكل', 'مؤكد', 'انتظار']
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text(item),
                          selected: filter == item,
                          onSelected: (_) => onFilterChanged(item),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (filteredAppointments.isEmpty)
              const _AppointmentsEmptyState()
            else
              ...filteredAppointments.map(
                (appointment) => _AppointmentTile(
                  appointment: appointment,
                  onStatusChanged: (status) => onStatusChanged(appointment, status),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// حالة توضيحية تظهر عندما لا توجد مواعيد ضمن التصفية الحالية.
class _AppointmentsEmptyState extends StatelessWidget {
  const _AppointmentsEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.calendar_month_outlined, size: 42, color: Colors.grey),
            SizedBox(height: 10),
            Text('لا توجد مواعيد في هذا التصنيف'),
          ],
        ),
      ),
    );
  }
}

/// بطاقة موعد تعرض بيانات الموعد وتوفر قائمة لتغيير حالته.
class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile({required this.appointment, required this.onStatusChanged});

  final Appointment appointment;
  final ValueChanged<String> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final statusColor = appointment.status == 'مؤكد' ? Colors.green : Colors.orange;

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
            Text(appointment.time, style: const TextStyle(fontWeight: FontWeight.bold)),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              onSelected: onStatusChanged,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'مؤكد', child: Text('تأكيد الموعد')),
                PopupMenuItem(value: 'انتظار', child: Text('وضع في الانتظار')),
              ],
              child: Text(
                appointment.status,
                style: TextStyle(fontSize: 12, color: statusColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
