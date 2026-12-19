import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/patient.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_fade_slide.dart';
import '../../widgets/app_gradient_button.dart';
import '../../widgets/app_search_field.dart';
import '../../widgets/app_status_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/medical_background.dart';

/// شاشة إدارة المرضى بهوية طبية عصرية مع بحث وفلاتر وإجراءات العرض والتعديل والحذف.
class PatientsScreen extends StatefulWidget {
  const PatientsScreen({
    required this.patients,
    required this.search,
    required this.onSearchChanged,
    required this.onAddPatient,
    required this.onEditPatient,
    required this.onDeletePatient,
    super.key,
  });

  final List<Patient> patients;
  final String search;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onAddPatient;
  final ValueChanged<Patient> onEditPatient;
  final ValueChanged<Patient> onDeletePatient;

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  String _genderFilter = 'الكل';

  List<Patient> get _filteredPatients {
    final query = widget.search.trim();
    return widget.patients.where((patient) {
      final matchesGender =
          _genderFilter == 'الكل' || patient.gender == _genderFilter;
      if (!matchesGender) return false;
      if (query.isEmpty) return true;
      return patient.name.contains(query) ||
          patient.phone.contains(query) ||
          patient.condition.contains(query);
    }).toList();
  }

  void _showPatientDetails(BuildContext context, Patient patient) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor:
                    AppTheme.medicalBlueColor.withValues(alpha: 0.12),
                child: Text(
                  patient.name.isEmpty ? '?' : patient.name.substring(0, 1),
                  style: const TextStyle(
                    color: AppTheme.medicalBlueColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  patient.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow(
                icon: Icons.phone_outlined,
                label: 'رقم الجوال',
                value: patient.phone,
              ),
              _DetailRow(
                icon: Icons.cake_outlined,
                label: 'العمر',
                value: '${patient.age} سنة',
              ),
              _DetailRow(
                icon: Icons.wc_rounded,
                label: 'الجنس',
                value: patient.gender,
              ),
              _DetailRow(
                icon: Icons.medical_information_outlined,
                label: 'سبب الزيارة',
                value: patient.condition,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                widget.onEditPatient(patient);
              },
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('تعديل'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredPatients = _filteredPatients;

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
                          'إدارة المرضى',
                          style: TextStyle(
                            fontSize: isCompact ? 23 : 26,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDarkColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.patients.length} مريض مسجل في النظام',
                          style: const TextStyle(
                            color: AppTheme.textMutedColor,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppGradientButton(
                    label: isCompact ? 'إضافة' : 'إضافة مريض',
                    icon: Icons.person_add_alt_1_rounded,
                    onPressed: widget.onAddPatient,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AppSearchField(
                value: widget.search,
                hintText: 'ابحث باسم المريض أو رقم الجوال أو سبب الزيارة',
                onChanged: widget.onSearchChanged,
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['الكل', 'ذكر', 'أنثى']
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(
                              item == 'ذكر'
                                  ? 'ذكور'
                                  : item == 'أنثى'
                                      ? 'إناث'
                                      : item,
                            ),
                            selected: _genderFilter == item,
                            onSelected: (_) =>
                                setState(() => _genderFilter = item),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 18),
              if (filteredPatients.isEmpty)
                EmptyState(
                  message: 'لا توجد نتائج مطابقة',
                  description:
                      'جرّب تغيير البحث أو أضف مريضاً جديداً إلى النظام',
                  useIllustration: true,
                  action: FilledButton.icon(
                    onPressed: widget.onAddPatient,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('إضافة مريض'),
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
                    mainAxisExtent: 156,
                  ),
                  itemCount: filteredPatients.length,
                  itemBuilder: (context, index) {
                    final patient = filteredPatients[index];
                    return AppFadeSlide(
                      delayMs: (index * 30).clamp(0, 240),
                      child: _PatientCard(
                        patient: patient,
                        onView: () => _showPatientDetails(context, patient),
                        onEdit: () => widget.onEditPatient(patient),
                        onDelete: () => widget.onDeletePatient(patient),
                      ),
                    );
                  },
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredPatients.length,
                  itemBuilder: (context, index) {
                    final patient = filteredPatients[index];
                    return AppFadeSlide(
                      delayMs: (index * 30).clamp(0, 240),
                      child: _PatientCard(
                        patient: patient,
                        onView: () => _showPatientDetails(context, patient),
                        onEdit: () => widget.onEditPatient(patient),
                        onDelete: () => widget.onDeletePatient(patient),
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

/// بطاقة مريض أنيقة تعرض المعلومات الأساسية وأزرار العرض والتعديل والحذف.
class _PatientCard extends StatefulWidget {
  const _PatientCard({
    required this.patient,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final Patient patient;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_PatientCard> createState() => _PatientCardState();
}

class _PatientCardState extends State<_PatientCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final patient = widget.patient;
    final firstLetter =
        patient.name.isEmpty ? '?' : patient.name.substring(0, 1);
    final isFemale = patient.gender == 'أنثى';
    final avatarColor =
        isFemale ? AppTheme.coralColor : AppTheme.medicalBlueColor;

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
                ? AppTheme.turquoiseColor.withValues(alpha: 0.55)
                : AppTheme.borderColor,
          ),
          boxShadow: _hovered ? AppTheme.hoverShadow : AppTheme.softShadow,
        ),
        child: AppCard(
          margin: EdgeInsets.zero,
          onTap: widget.onView,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: avatarColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      firstLetter,
                      style: TextStyle(
                        color: avatarColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient.name,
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
                          '${patient.age} سنة • ${patient.phone}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textMutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppStatusBadge(
                    label: patient.gender,
                    color: avatarColor,
                    showDot: false,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.notes_rounded,
                          size: 16,
                          color: AppTheme.textMutedColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            patient.condition,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textDarkColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'عرض التفاصيل',
                    onPressed: widget.onView,
                    icon: const Icon(
                      Icons.visibility_outlined,
                      size: 20,
                      color: AppTheme.medicalBlueColor,
                    ),
                  ),
                  IconButton(
                    tooltip: 'تعديل البيانات',
                    onPressed: widget.onEdit,
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AppTheme.turquoiseColor,
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف المريض',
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceSoftColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppTheme.medicalBlueColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textMutedColor,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDarkColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
