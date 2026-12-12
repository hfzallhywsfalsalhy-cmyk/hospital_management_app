import 'package:flutter/material.dart';

import '../../models/appointment.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';

/// شاشة عرض المواعيد والحجوزات.
///
/// تستقبل المواعيد من `HospitalShell` بعد تحميلها محليًا، وترسل تغيير الحالة
/// وطلبات التعديل والحذف إلى الشاشة الأب حتى يتم حفظها عبر المستودع المحلي.
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({
    required this.appointments,
    required this.filter,
    required this.onFilterChanged,
    required this.onStatusChanged,
    required this.onAddAppointment,
    required this.onEditAppointment,
    required this.onDeleteAppointment,
    super.key,
  });

  final List<Appointment> appointments;
  final String filter;
  final ValueChanged<String> onFilterChanged;
  final void Function(Appointment appointment, String status) onStatusChanged;
  final VoidCallback onAddAppointment;
  final ValueChanged<Appointment> onEditAppointment;
  final ValueChanged<Appointment> onDeleteAppointment;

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
              const EmptyState(
                message: 'لا توجد مواعيد في هذا التصنيف',
                icon: Icons.calendar_month_outlined,
              )
            else
              ...filteredAppointments.map(
                (appointment) => _AppointmentTile(
                  appointment: appointment,
                  onStatusChanged: (status) => onStatusChanged(appointment, status),
                  onEdit: () => onEditAppointment(appointment),
                  onDelete: () => onDeleteAppointment(appointment),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// بطاقة موعد تعرض البيانات وتوفر تغيير الحالة والتعديل والحذف.
class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile({
    required this.appointment,
    required this.onStatusChanged,
    required this.onEdit,
    required this.onDelete,
  });

  final Appointment appointment;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final statusColor = appointment.status == 'مؤكد' ? Colors.green : Colors.orange;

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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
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
            PopupMenuButton<String>(
              tooltip: 'إجراءات الموعد',
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('تعديل الموعد')),
                PopupMenuItem(value: 'delete', child: Text('حذف الموعد')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
