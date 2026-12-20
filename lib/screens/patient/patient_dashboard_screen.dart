import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/booking_appointment.dart';
import '../../services/appointment_service.dart';
import 'patient_booking_screen.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_gradient_button.dart';

/// لوحة المريض الأولية، وستُربط بقائمة الأطباء والحجز في المرحلة التالية.
class PatientDashboardScreen extends StatelessWidget {
  const PatientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildWelcome(),
                    const SizedBox(height: 22),
                    _buildQuickActions(),
                    const SizedBox(height: 22),
                    _buildAppointments(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Color(0x33FFFFFF),
            child: Icon(Icons.person_rounded, color: Colors.white, size: 32),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مرحبًا بك في حسابك الصحي',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text('احجز موعدك وتابع رحلتك العلاجية بسهولة.',
                    style: TextStyle(color: Color(0xE6FFFFFF))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        final children = [
          Expanded(
            child: AppGradientButton(
              label: 'احجز موعدًا',
              icon: Icons.add_circle_outline_rounded,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PatientBookingScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.medical_services_outlined),
              label: const Text('ابحث عن طبيب'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ];
        return isWide
            ? Row(children: children)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  children[0],
                  const SizedBox(height: 12),
                  children[2],
                ],
              );
      },
    );
  }

  Widget _buildAppointments() {
    final patientId = FirebaseAuth.instance.currentUser?.uid;
    if (patientId == null) return const SizedBox.shrink();

    return StreamBuilder<List<BookingAppointment>>(
      stream: AppointmentService().watchPatientAppointments(patientId),
      builder: (context, snapshot) {
        final appointments = snapshot.data ?? const <BookingAppointment>[];
        return AppCard(
          padding: const EdgeInsets.all(20),
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('مواعيدي القادمة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                const Text('تعذر تحميل المواعيد')
              else if (appointments.isEmpty)
                const Text(
                    'لا توجد مواعيد قادمة. ابدأ بالبحث عن طبيب مناسب وحجز موعدك.'),
              ...appointments.take(5).map(_appointmentTile),
            ],
          ),
        );
      },
    );
  }

  Widget _appointmentTile(BookingAppointment appointment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSoftColor,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_outlined,
              color: AppTheme.medicalBlueColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appointment.doctorName,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(
                  '${appointment.date.day}/${appointment.date.month}/${appointment.date.year} • ${appointment.time}',
                  style: const TextStyle(color: AppTheme.textMutedColor),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_statusLabel(appointment.status),
                  style: TextStyle(
                      color: _statusColor(appointment.status),
                      fontWeight: FontWeight.w700)),
              if (appointment.status == BookingStatus.pending ||
                  appointment.status == BookingStatus.confirmed)
                TextButton(
                  onPressed: () => AppointmentService()
                      .cancelAppointment(appointment.id),
                  style: TextButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      padding: EdgeInsets.zero),
                  child: const Text('إلغاء'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusLabel(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 'انتظار';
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

  Color _statusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return AppTheme.warningColor;
      case BookingStatus.confirmed:
        return AppTheme.successColor;
      case BookingStatus.completed:
        return AppTheme.medicalBlueColor;
      case BookingStatus.cancelled:
      case BookingStatus.rejected:
        return AppTheme.errorColor;
    }
  }
}
