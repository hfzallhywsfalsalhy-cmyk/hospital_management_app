import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/appointment.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_fade_slide.dart';
import '../../widgets/app_section_header.dart';
import '../../widgets/app_stat_card.dart';
import '../../widgets/app_status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/medical_background.dart';

/// شاشة لوحة التحكم الرئيسية بهوية طبية عصرية وإحصائيات مرتبطة بالبيانات الحقيقية.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.patientCount,
    required this.appointmentCount,
    required this.appointments,
    required this.onNavigate,
    this.activeDoctorCount = 0,
    this.onAddPatient,
    this.onAddAppointment,
    super.key,
  });

  final int patientCount;
  final int appointmentCount;
  final int activeDoctorCount;
  final List<Appointment> appointments;
  final ValueChanged<int> onNavigate;
  final VoidCallback? onAddPatient;
  final VoidCallback? onAddAppointment;

  int get _pendingCount =>
      appointments.where((appointment) => appointment.status == 'انتظار').length;

  @override
  Widget build(BuildContext context) {
    return MedicalBackground(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 680;
          final horizontalPadding = isCompact ? 16.0 : 28.0;
          final contentWidth = constraints.maxWidth - (horizontalPadding * 2);

          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isCompact ? 16 : 24,
              horizontalPadding,
              36,
            ),
            children: [
              AppFadeSlide(
                child: _HeroHeader(
                  isCompact: isCompact,
                  onAddPatient: onAddPatient ?? () => onNavigate(1),
                  onAddAppointment: onAddAppointment ?? () => onNavigate(3),
                ),
              ),
              const SizedBox(height: 26),
              const AppSectionHeader(
                title: 'ملخص الأداء اليوم',
                subtitle: 'إحصائيات فورية محدثة من بيانات المستشفى',
                icon: Icons.insights_rounded,
              ),
              const SizedBox(height: 14),
              AppFadeSlide(
                delayMs: 80,
                child: _StatisticsGrid(
                  availableWidth: contentWidth,
                  patientCount: patientCount,
                  appointmentCount: appointmentCount,
                  activeDoctorCount: activeDoctorCount,
                  pendingCount: _pendingCount,
                  onNavigate: onNavigate,
                ),
              ),
              const SizedBox(height: 28),
              AppSectionHeader(
                title: 'المواعيد القادمة',
                subtitle: 'أحدث الحجوزات المسجلة في النظام',
                icon: Icons.calendar_month_rounded,
                action: TextButton.icon(
                  onPressed: () => onNavigate(3),
                  icon: const Icon(Icons.arrow_back_rounded, size: 17),
                  label: const Text('عرض الكل'),
                ),
              ),
              const SizedBox(height: 12),
              if (appointments.isEmpty)
                EmptyState(
                  message: 'لا توجد مواعيد مسجلة حالياً',
                  description: 'ابدأ بحجز موعد جديد للمرضى من هنا',
                  useIllustration: true,
                  action: FilledButton.icon(
                    onPressed: onAddAppointment ?? () => onNavigate(3),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('حجز موعد'),
                  ),
                )
              else
                ...appointments.take(4).toList().asMap().entries.map(
                      (entry) => AppFadeSlide(
                        delayMs: 120 + (entry.key * 45),
                        child: _DashboardAppointmentTile(
                          appointment: entry.value,
                          onTap: () => onNavigate(3),
                        ),
                      ),
                    ),
              const SizedBox(height: 26),
              const AppSectionHeader(
                title: 'إجراءات سريعة',
                subtitle: 'وصول مباشر إلى أهم مهام الإدارة',
                icon: Icons.bolt_rounded,
              ),
              const SizedBox(height: 12),
              AppFadeSlide(
                delayMs: 160,
                child: _QuickActionsGrid(
                  availableWidth: contentWidth,
                  onAddPatient: onAddPatient ?? () => onNavigate(1),
                  onAddAppointment: onAddAppointment ?? () => onNavigate(3),
                  onViewPatients: () => onNavigate(1),
                  onViewDoctors: () => onNavigate(2),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// رأس ترحيبي بصورة طبية هادئة وطبقة Gradient شفافة تحافظ على وضوح النص.
class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.isCompact,
    required this.onAddPatient,
    required this.onAddAppointment,
  });

  final bool isCompact;
  final VoidCallback onAddPatient;
  final VoidCallback onAddAppointment;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: isCompact ? 190 : 210),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: AppTheme.heroGradient,
        boxShadow: [
          BoxShadow(
            color: AppTheme.navyColor.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // خلفية الصورة الطبية مع بديل آمن في حال تعذر التحميل
          Positioned.fill(
            child: Image.asset(
              'assets/images/hero_medical.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.centerLeft,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          // طبقة Gradient شفافة لوضوح النص العربي فوق الصورة
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppTheme.heroOverlayGradient,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isCompact ? 22 : 30),
            child: Flex(
              direction: isCompact ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: isCompact
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                if (isCompact)
                  _buildContent()
                else
                  Expanded(child: _buildContent()),
                if (!isCompact) ...[
                  const SizedBox(width: 24),
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.28),
                      ),
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_rounded, color: AppTheme.warmYellowColor, size: 16),
              SizedBox(width: 6),
              Text(
                'مستشفى الشفاء • نظام الإدارة الطبي',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'مرحبًا بك في لوحة التحكم',
          style: TextStyle(
            color: Colors.white,
            fontSize: isCompact ? 23 : 27,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'تابع إدارة المرضى والمواعيد والفريق الطبي بسهولة ووضوح',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.90),
            fontSize: isCompact ? 13.5 : 15,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: onAddPatient,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.navyColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
              label: const Text('إضافة مريض'),
            ),
            OutlinedButton.icon(
              onPressed: onAddAppointment,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.75),
                  width: 1.3,
                ),
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              icon: const Icon(Icons.calendar_today_rounded, size: 17),
              label: const Text('حجز موعد'),
            ),
          ],
        ),
      ],
    );
  }
}

/// شبكة بطاقات الإحصائيات المتجاوبة المرتبطة بالأرقام الحقيقية.
class _StatisticsGrid extends StatelessWidget {
  const _StatisticsGrid({
    required this.availableWidth,
    required this.patientCount,
    required this.appointmentCount,
    required this.activeDoctorCount,
    required this.pendingCount,
    required this.onNavigate,
  });

  final double availableWidth;
  final int patientCount;
  final int appointmentCount;
  final int activeDoctorCount;
  final int pendingCount;
  final ValueChanged<int> onNavigate;

  int get _crossAxisCount {
    if (availableWidth >= 820) return 4;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    const spacing = 14.0;
    final columns = _crossAxisCount;
    final cardWidth = (availableWidth - (spacing * (columns - 1))) / columns;

    final cards = [
      AppStatCard(
        title: 'إجمالي المرضى',
        value: '$patientCount',
        subtitle: 'سجل محفوظ بالنظام',
        icon: Icons.people_alt_rounded,
        color: AppTheme.medicalBlueColor,
        onTap: () => onNavigate(1),
      ),
      AppStatCard(
        title: 'مواعيد اليوم',
        value: '$appointmentCount',
        subtitle: 'إجمالي الحجوزات',
        icon: Icons.event_available_rounded,
        color: AppTheme.turquoiseColor,
        onTap: () => onNavigate(3),
      ),
      AppStatCard(
        title: 'الأطباء المتاحون',
        value: '$activeDoctorCount',
        subtitle: 'ضمن الفريق الطبي',
        icon: Icons.medical_services_rounded,
        color: AppTheme.medicalGreenColor,
        onTap: () => onNavigate(2),
      ),
      AppStatCard(
        title: 'قيد الانتظار',
        value: '$pendingCount',
        subtitle: 'مواعيد تحتاج تأكيد',
        icon: Icons.hourglass_top_rounded,
        color: AppTheme.warningColor,
        onTap: () => onNavigate(3),
      ),
    ];

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: cards
          .map((card) => SizedBox(width: cardWidth, child: card))
          .toList(),
    );
  }
}

/// بطاقة عرض موعد مختصر داخل لوحة التحكم.
class _DashboardAppointmentTile extends StatelessWidget {
  const _DashboardAppointmentTile({
    required this.appointment,
    required this.onTap,
  });

  final Appointment appointment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = AppTheme.appointmentStatusColor(appointment.status);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.medicalBlueColor.withValues(alpha: 0.14),
                  AppTheme.turquoiseColor.withValues(alpha: 0.14),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppTheme.medicalBlueColor,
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
                    fontSize: 15,
                    color: AppTheme.textDarkColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${appointment.doctor} • ${appointment.specialty}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMutedColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: AppTheme.medicalBlueColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    appointment.time,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: AppTheme.textDarkColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              AppStatusBadge(
                label: appointment.status,
                color: statusColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// شبكة الإجراءات السريعة مع شرح مختصر وألوان هادئة.
class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.availableWidth,
    required this.onAddPatient,
    required this.onAddAppointment,
    required this.onViewPatients,
    required this.onViewDoctors,
  });

  final double availableWidth;
  final VoidCallback onAddPatient;
  final VoidCallback onAddAppointment;
  final VoidCallback onViewPatients;
  final VoidCallback onViewDoctors;

  @override
  Widget build(BuildContext context) {
    final columns = availableWidth >= 820 ? 4 : 2;
    const spacing = 12.0;
    final cardWidth = (availableWidth - (spacing * (columns - 1))) / columns;

    final items = [
      _QuickActionItem(
        title: 'إضافة مريض',
        subtitle: 'تسجيل ملف طبي جديد',
        icon: Icons.person_add_alt_1_rounded,
        color: AppTheme.medicalBlueColor,
        onTap: onAddPatient,
      ),
      _QuickActionItem(
        title: 'حجز موعد',
        subtitle: 'تنسيق زيارة مع طبيب',
        icon: Icons.add_circle_outline_rounded,
        color: AppTheme.turquoiseColor,
        onTap: onAddAppointment,
      ),
      _QuickActionItem(
        title: 'عرض المرضى',
        subtitle: 'البحث وإدارة السجلات',
        icon: Icons.folder_shared_outlined,
        color: AppTheme.medicalGreenColor,
        onTap: onViewPatients,
      ),
      _QuickActionItem(
        title: 'عرض الأطباء',
        subtitle: 'متابعة التخصصات والحالة',
        icon: Icons.medical_information_outlined,
        color: AppTheme.coralColor,
        onTap: onViewDoctors,
      ),
    ];

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: items
          .map((item) => SizedBox(width: cardWidth, child: item))
          .toList(),
    );
  }
}

class _QuickActionItem extends StatefulWidget {
  const _QuickActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_QuickActionItem> createState() => _QuickActionItemState();
}

class _QuickActionItemState extends State<_QuickActionItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(
            color: _hovered
                ? widget.color.withValues(alpha: 0.45)
                : AppTheme.borderColor,
          ),
          boxShadow: _hovered ? AppTheme.hoverShadow : AppTheme.softShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 22),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      color: AppTheme.textDarkColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMutedColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
