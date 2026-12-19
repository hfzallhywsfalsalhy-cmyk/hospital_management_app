import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/appointment.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_fade_slide.dart';
import '../../widgets/app_gradient_button.dart';
import '../../widgets/app_status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/medical_background.dart';

/// شاشة إدارة المواعيد والحجوزات بتصميم Timeline حديث وشارات حالة واضحة.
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

  static const List<String> _filters = [
    'الكل',
    'مؤكد',
    'انتظار',
    'مكتمل',
    'ملغي',
  ];

  @override
  Widget build(BuildContext context) {
    final filteredAppointments = filter == 'الكل'
        ? appointments
        : appointments
            .where((appointment) => appointment.status == filter)
            .toList();

    return MedicalBackground(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 680;
          final horizontalPadding = isCompact ? 16.0 : 28.0;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isCompact ? 16 : 24,
              horizontalPadding,
              88,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'المواعيد والحجوزات',
                          style: TextStyle(
                            fontSize: isCompact ? 23 : 26,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDarkColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${appointments.length} موعد مسجل • إدارة سريعة لحالات الحجز',
                          style: const TextStyle(
                            color: AppTheme.textMutedColor,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppGradientButton(
                    label: isCompact ? 'حجز' : 'حجز موعد',
                    icon: Icons.add_rounded,
                    onPressed: onAddAppointment,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters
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
              const SizedBox(height: 18),
              if (filteredAppointments.isEmpty)
                EmptyState(
                  message: 'لا توجد مواعيد في هذا التصنيف',
                  description: 'يمكنك اختيار تصنيف آخر أو حجز موعد جديد الآن',
                  useIllustration: true,
                  action: FilledButton.icon(
                    onPressed: onAddAppointment,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('حجز موعد جديد'),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredAppointments.length,
                  itemBuilder: (context, index) {
                    final appointment = filteredAppointments[index];
                    return AppFadeSlide(
                      delayMs: (index * 30).clamp(0, 240),
                      child: _AppointmentCard(
                        appointment: appointment,
                        onStatusChanged: (status) =>
                            onStatusChanged(appointment, status),
                        onEdit: () => onEditAppointment(appointment),
                        onDelete: () => onDeleteAppointment(appointment),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

/// بطاقة موعد تبرز الوقت والحالة بألوان هادئة وتوفر قائمة لتغيير الحالة.
class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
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
    final statusColor = AppTheme.appointmentStatusColor(appointment.status);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // عمود الوقت المميز بلون الحالة
          Container(
            width: 82,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: statusColor.withValues(alpha: 0.28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.schedule_rounded, size: 18, color: statusColor),
                const SizedBox(height: 4),
                Text(
                  appointment.time,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.patient,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                    color: AppTheme.textDarkColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${appointment.doctor} • ${appointment.specialty}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMutedColor,
                  ),
                ),
                const SizedBox(height: 8),
                PopupMenuButton<String>(
                  tooltip: 'تغيير حالة الموعد',
                  onSelected: onStatusChanged,
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'مؤكد', child: Text('تأكيد الموعد')),
                    PopupMenuItem(value: 'انتظار', child: Text('وضع في الانتظار')),
                    PopupMenuItem(value: 'مكتمل', child: Text('تحديد كمكتمل')),
                    PopupMenuItem(value: 'ملغي', child: Text('إلغاء الموعد')),
                  ],
                  child: AppStatusBadge(
                    label: appointment.status,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'تعديل الموعد',
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppTheme.medicalBlueColor,
                ),
              ),
              IconButton(
                tooltip: 'حذف الموعد',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: AppTheme.coralColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
