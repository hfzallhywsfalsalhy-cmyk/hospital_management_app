import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/doctor.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_fade_slide.dart';
import '../../widgets/app_gradient_button.dart';
import '../../widgets/app_status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/medical_background.dart';

/// شاشة الأطباء والعيادات ببطاقات احترافية وشارات حالة ملونة.
class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({
    required this.doctors,
    required this.onAddDoctor,
    required this.onEditDoctor,
    required this.onDeleteDoctor,
    super.key,
  });

  final List<Doctor> doctors;
  final VoidCallback onAddDoctor;
  final ValueChanged<Doctor> onEditDoctor;
  final ValueChanged<Doctor> onDeleteDoctor;

  @override
  Widget build(BuildContext context) {
    return MedicalBackground(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 680;
          final isWide = constraints.maxWidth >= 900;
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
                          'الأطباء والعيادات',
                          style: TextStyle(
                            fontSize: isCompact ? 23 : 26,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDarkColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${doctors.length} طبيب ضمن الفريق الطبي',
                          style: const TextStyle(
                            color: AppTheme.textMutedColor,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppGradientButton(
                    label: isCompact ? 'إضافة' : 'إضافة طبيب',
                    icon: Icons.person_add_alt_1_rounded,
                    onPressed: onAddDoctor,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (doctors.isEmpty)
                EmptyState(
                  message: 'لا توجد بيانات للأطباء',
                  description: 'أضف أول طبيب لبدء إدارة العيادات والمواعيد',
                  useIllustration: true,
                  action: FilledButton.icon(
                    onPressed: onAddDoctor,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('إضافة طبيب'),
                  ),
                )
              else if (isWide)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 122,
                  ),
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    return AppFadeSlide(
                      delayMs: (index * 35).clamp(0, 240),
                      child: _DoctorCard(
                        doctor: doctor,
                        onEdit: () => onEditDoctor(doctor),
                        onDelete: () => onDeleteDoctor(doctor),
                      ),
                    );
                  },
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    return AppFadeSlide(
                      delayMs: (index * 35).clamp(0, 240),
                      child: _DoctorCard(
                        doctor: doctor,
                        onEdit: () => onEditDoctor(doctor),
                        onDelete: () => onDeleteDoctor(doctor),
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

/// بطاقة طبيب تعرض الاسم والتخصص والحالة وإجراءات التعديل والحذف.
class _DoctorCard extends StatefulWidget {
  const _DoctorCard({
    required this.doctor,
    required this.onEdit,
    required this.onDelete,
  });

  final Doctor doctor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_DoctorCard> createState() => _DoctorCardState();
}

class _DoctorCardState extends State<_DoctorCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final statusColor = AppTheme.doctorStatusColor(doctor.status);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(
            color: _hovered
                ? statusColor.withValues(alpha: 0.5)
                : AppTheme.borderColor,
          ),
          boxShadow: _hovered ? AppTheme.hoverShadow : AppTheme.softShadow,
        ),
        child: AppCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.medicalBlueColor.withValues(alpha: 0.14),
                      AppTheme.turquoiseColor.withValues(alpha: 0.18),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  doctor.icon,
                  color: AppTheme.medicalBlueColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                        color: AppTheme.textDarkColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      doctor.specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMutedColor,
                      ),
                    ),
                    const SizedBox(height: 7),
                    AppStatusBadge(
                      label: doctor.status,
                      color: statusColor,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'تعديل الطبيب',
                    onPressed: widget.onEdit,
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AppTheme.medicalBlueColor,
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف الطبيب',
                    onPressed: widget.onDelete,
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
        ),
      ),
    );
  }
}
