import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/booking_appointment.dart';
import '../../services/appointment_service.dart';
import '../../widgets/app_card.dart';

/// لوحة الطبيب الأولية، وسيتم ربطها بالمواعيد والمرضى بعد اكتمال الصلاحيات.
class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 850;
              return SingleChildScrollView(
                padding: EdgeInsets.all(isWide ? 32 : 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1250),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 22),
                        _buildStats(isWide),
                        const SizedBox(height: 22),
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildAppointments()),
                              const SizedBox(width: 18),
                              Expanded(child: _buildPatients()),
                            ],
                          )
                        else ...[
                          _buildAppointments(),
                          const SizedBox(height: 18),
                          _buildPatients(),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: Color(0x33FFFFFF),
            child: Icon(Icons.medical_services_rounded,
                color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مرحبًا بك في لوحة الطبيب',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text('تابع مواعيدك ومرضى عيادتك من مكان واحد.',
                    style: TextStyle(color: Color(0xE6FFFFFF))),
              ],
            ),
          ),
          Icon(Icons.notifications_none_rounded,
              color: Colors.white.withValues(alpha: 0.9), size: 28),
        ],
      ),
    );
  }

  Widget _buildStats(bool isWide) {
    final stats = [
      ('مواعيد اليوم', '0', Icons.calendar_today_rounded, AppTheme.medicalBlueColor),
      ('مرضاي', '0', Icons.people_alt_rounded, AppTheme.turquoiseColor),
      ('بانتظار الرد', '0', Icons.pending_actions_rounded, AppTheme.warningColor),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWide ? 3 : 1,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        mainAxisExtent: 112,
      ),
      itemBuilder: (_, index) {
        final stat = stats[index];
        return AppCard(
          padding: const EdgeInsets.all(18),
          margin: EdgeInsets.zero,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: stat.$4.withValues(alpha: 0.12),
                foregroundColor: stat.$4,
                child: Icon(stat.$3),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(stat.$1,
                      style: const TextStyle(color: AppTheme.textMutedColor)),
                  const SizedBox(height: 5),
                  Text(stat.$2,
                      style: const TextStyle(
                          fontSize: 25, fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppointments() {
    final doctorId = FirebaseAuth.instance.currentUser?.uid;
    if (doctorId == null) {
      return const _DoctorEmptyRow(
        icon: Icons.lock_outline,
        title: 'يلزم تسجيل الدخول',
        message: 'لا يمكن تحميل مواعيد الطبيب دون حساب فعّال.',
      );
    }

    return StreamBuilder<List<BookingAppointment>>(
      stream: AppointmentService().watchDoctorAppointments(doctorId),
      builder: (context, snapshot) {
        final appointments = snapshot.data ?? const <BookingAppointment>[];
        return AppCard(
          padding: const EdgeInsets.all(20),
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('طلبات المواعيد',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                const _DoctorEmptyRow(
                  icon: Icons.error_outline,
                  title: 'تعذر تحميل المواعيد',
                  message: 'تحقق من اتصال Firebase وصلاحيات الحساب.',
                )
              else if (appointments.isEmpty)
                const _DoctorEmptyRow(
                  icon: Icons.event_available_outlined,
                  title: 'لا توجد مواعيد بعد',
                  message: 'ستظهر هنا طلبات المرضى الجديدة.',
                )
              else
                ...appointments.take(5).map(_appointmentCard),
            ],
          ),
        );
      },
    );
  }

  Widget _appointmentCard(BookingAppointment appointment) {
    final isPending = appointment.status == BookingStatus.pending;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSoftColor,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 19,
                child: Icon(Icons.person_outline_rounded, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(appointment.patientName,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              Text(appointment.time,
                  style: const TextStyle(
                      color: AppTheme.medicalBlueColor,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${appointment.date.day}/${appointment.date.month}/${appointment.date.year}  •  ${_statusLabel(appointment.status)}',
            style: const TextStyle(color: AppTheme.textMutedColor),
          ),
          if (isPending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => AppointmentService().updateStatus(
                        appointment.id, BookingStatus.rejected),
                    child: const Text('رفض'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => AppointmentService().updateStatus(
                        appointment.id, BookingStatus.confirmed),
                    child: const Text('قبول'),
                  ),
                ),
              ],
            ),
          ] else if (appointment.status == BookingStatus.confirmed)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => AppointmentService().updateStatus(
                    appointment.id, BookingStatus.completed),
                icon: const Icon(Icons.task_alt_rounded, size: 18),
                label: const Text('تحديد كمكتمل'),
              ),
            ),
        ],
      ),
    );
  }

  String _statusLabel(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 'بانتظار الرد';
      case BookingStatus.confirmed:
        return 'مؤكد';
      case BookingStatus.completed:
        return 'مكتمل';
      case BookingStatus.cancelled:
        return 'ملغي';
      case BookingStatus.rejected:
        return 'مرفوض';
    }
  }

  Widget _buildPatients() {
    return AppCard(
      padding: const EdgeInsets.all(20),
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('مرضاي',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 18),
          const _DoctorEmptyRow(
            icon: Icons.people_outline_rounded,
            title: 'لا يوجد مرضى مرتبطون',
            message: 'سيظهر المرضى بعد قبول مواعيدهم وربطهم بك.',
          ),
        ],
      ),
    );
  }
}

class _DoctorEmptyRow extends StatelessWidget {
  const _DoctorEmptyRow({required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSoftColor,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.medicalBlueColor, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(message,
                    style: const TextStyle(
                        color: AppTheme.textMutedColor, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
