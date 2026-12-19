import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../models/patient.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_fade_slide.dart';
import '../../widgets/app_section_header.dart';
import '../../widgets/app_stat_card.dart';
import '../../widgets/medical_background.dart';

/// شاشة التقارير والإحصائيات المحسوبة مباشرة من البيانات الحقيقية في التطبيق.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({
    required this.patients,
    required this.appointments,
    required this.doctors,
    super.key,
  });

  final List<Patient> patients;
  final List<Appointment> appointments;
  final List<Doctor> doctors;

  @override
  Widget build(BuildContext context) {
    final confirmedCount =
        appointments.where((a) => a.status == 'مؤكد').length;
    final pendingCount =
        appointments.where((a) => a.status == 'انتظار').length;
    final completedCount =
        appointments.where((a) => a.status == 'مكتمل').length;
    final cancelledCount =
        appointments.where((a) => a.status == 'ملغي').length;
    final availableDoctors =
        doctors.where((d) => d.status != 'في إجازة').length;

    final totalAppointments = appointments.isEmpty ? 1 : appointments.length;

    // تجميع المواعيد حسب التخصص
    final specialtyCounts = <String, int>{};
    for (final appointment in appointments) {
      final key = appointment.specialty.isEmpty
          ? 'غير محدد'
          : appointment.specialty;
      specialtyCounts[key] = (specialtyCounts[key] ?? 0) + 1;
    }

    return MedicalBackground(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 680;
          final horizontalPadding = isCompact ? 16.0 : 28.0;
          final contentWidth = constraints.maxWidth - (horizontalPadding * 2);
          final columns = contentWidth >= 820 ? 4 : 2;
          const spacing = 14.0;
          final cardWidth =
              (contentWidth - (spacing * (columns - 1))) / columns;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isCompact ? 16 : 24,
              horizontalPadding,
              36,
            ),
            children: [
              Text(
                'التقارير والإحصائيات',
                style: TextStyle(
                  fontSize: isCompact ? 23 : 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDarkColor,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'نظرة تحليلية مباشرة على بيانات المرضى والمواعيد والفريق الطبي',
                style: TextStyle(
                  color: AppTheme.textMutedColor,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 22),
              AppFadeSlide(
                child: Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: AppStatCard(
                        title: 'إجمالي المرضى',
                        value: '${patients.length}',
                        icon: Icons.people_alt_rounded,
                        color: AppTheme.medicalBlueColor,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: AppStatCard(
                        title: 'مواعيد مؤكدة',
                        value: '$confirmedCount',
                        icon: Icons.check_circle_outline_rounded,
                        color: AppTheme.medicalGreenColor,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: AppStatCard(
                        title: 'قيد الانتظار',
                        value: '$pendingCount',
                        icon: Icons.hourglass_bottom_rounded,
                        color: AppTheme.warningColor,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: AppStatCard(
                        title: 'أطباء متاحون',
                        value: '$availableDoctors / ${doctors.length}',
                        icon: Icons.medical_services_rounded,
                        color: AppTheme.turquoiseColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const AppSectionHeader(
                title: 'توزيع حالات المواعيد',
                subtitle: 'نسبة كل حالة من إجمالي المواعيد المسجلة',
                icon: Icons.pie_chart_outline_rounded,
              ),
              const SizedBox(height: 12),
              AppFadeSlide(
                delayMs: 80,
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _ProgressRow(
                        label: 'مؤكد',
                        count: confirmedCount,
                        ratio: confirmedCount / totalAppointments,
                        color: AppTheme.medicalGreenColor,
                      ),
                      const SizedBox(height: 14),
                      _ProgressRow(
                        label: 'انتظار',
                        count: pendingCount,
                        ratio: pendingCount / totalAppointments,
                        color: AppTheme.warningColor,
                      ),
                      const SizedBox(height: 14),
                      _ProgressRow(
                        label: 'مكتمل',
                        count: completedCount,
                        ratio: completedCount / totalAppointments,
                        color: AppTheme.medicalBlueColor,
                      ),
                      const SizedBox(height: 14),
                      _ProgressRow(
                        label: 'ملغي',
                        count: cancelledCount,
                        ratio: cancelledCount / totalAppointments,
                        color: AppTheme.coralColor,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const AppSectionHeader(
                title: 'المواعيد حسب التخصص',
                icon: Icons.local_hospital_outlined,
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: specialtyCounts.isEmpty
                    ? const Text(
                        'لا توجد بيانات مواعيد لعرضها بعد.',
                        style: TextStyle(color: AppTheme.textMutedColor),
                      )
                    : Column(
                        children: specialtyCounts.entries
                            .map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _ProgressRow(
                                  label: entry.key,
                                  count: entry.value,
                                  ratio: entry.value / totalAppointments,
                                  color: AppTheme.turquoiseColor,
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.count,
    required this.ratio,
    required this.color,
  });

  final String label;
  final int count;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final safeRatio = ratio.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.textDarkColor,
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: safeRatio,
            minHeight: 9,
            backgroundColor: AppTheme.surfaceSoftColor,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
