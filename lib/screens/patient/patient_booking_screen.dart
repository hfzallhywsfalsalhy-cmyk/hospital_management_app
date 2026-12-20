import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/booking_appointment.dart';
import '../../models/user_profile.dart';
import '../../services/account_service.dart';
import '../../services/appointment_service.dart';
import '../../services/directory_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/loading_view.dart';

/// شاشة حجز موعد للمريض مع طبيب معتمد.
class PatientBookingScreen extends StatefulWidget {
  const PatientBookingScreen({super.key});

  @override
  State<PatientBookingScreen> createState() => _PatientBookingScreenState();
}

class _PatientBookingScreenState extends State<PatientBookingScreen> {
  final _directoryService = DirectoryService();
  final _appointmentService = AppointmentService();
  final _accountService = AccountService();
  final _notesController = TextEditingController();

  UserProfile? _selectedDoctor;
  DateTime? _selectedDate;
  String? _selectedTime;
  bool _isBooking = false;

  static const _times = [
    '09:00 ص',
    '10:00 ص',
    '11:00 ص',
    '12:00 م',
    '01:00 م',
    '02:00 م',
    '03:00 م',
    '04:00 م',
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      initialDate: _selectedDate ?? now,
      locale: const Locale('ar'),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _book() async {
    if (_selectedDoctor == null || _selectedDate == null || _selectedTime == null) {
      _showMessage('اختر الطبيب والتاريخ والوقت أولًا');
      return;
    }

    final patientUid = FirebaseAuth.instance.currentUser?.uid;
    if (patientUid == null) {
      _showMessage('يجب تسجيل الدخول قبل حجز الموعد');
      return;
    }

    setState(() => _isBooking = true);
    try {
      final patient = await _accountService.currentProfile();
      if (patient == null) {
        _showMessage('تعذر العثور على ملف المريض');
        return;
      }

      final appointment = BookingAppointment(
        id: '',
        patientId: patientUid,
        doctorId: _selectedDoctor!.uid,
        patientName: patient.fullName,
        doctorName: _selectedDoctor!.fullName,
        specialty: _selectedDoctor!.specialty,
        date: _selectedDate!,
        time: _selectedTime!,
        status: BookingStatus.pending,
        notes: _notesController.text.trim(),
      );

      final result = await _appointmentService.bookAppointment(appointment);
      if (!mounted) return;
      if (result == BookingResult.slotTaken) {
        _showMessage('هذا الوقت محجوز، اختر وقتًا آخر');
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('تم إرسال طلب الحجز للطبيب بنجاح'),
        backgroundColor: AppTheme.successColor,
      ));
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _showMessage('تعذر إرسال الحجز، تحقق من اتصال الإنترنت');
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حجز موعد جديد')),
        body: StreamBuilder<List<UserProfile>>(
          stream: _directoryService.watchApprovedDoctors(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingView();
            }
            if (snapshot.hasError) {
              return const Center(child: Text('تعذر تحميل الأطباء المعتمدين'));
            }
            final doctors = snapshot.data ?? const <UserProfile>[];
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final content = [
                  _buildDoctors(doctors),
                  _buildBookingDetails(),
                ];
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: content[0]),
                                const SizedBox(width: 18),
                                Expanded(child: content[1]),
                              ],
                            )
                          : Column(children: [content[0], content[1]]),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildDoctors(List<UserProfile> doctors) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('اختر الطبيب',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          if (doctors.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('لا يوجد أطباء معتمدون متاحون حاليًا',
                  textAlign: TextAlign.center),
            )
          else
            ...doctors.map(_doctorTile),
        ],
      ),
    );
  }

  Widget _doctorTile(UserProfile doctor) {
    final selected = _selectedDoctor?.uid == doctor.uid;
    return Card(
      elevation: 0,
      color: selected ? AppTheme.surfaceSoftColor : Colors.transparent,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: selected ? AppTheme.medicalBlueColor : AppTheme.borderColor,
        ),
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: RadioListTile<String>(
        value: doctor.uid,
        groupValue: _selectedDoctor?.uid,
        onChanged: (_) => setState(() => _selectedDoctor = doctor),
        title: Text(doctor.fullName,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(doctor.specialty.isEmpty ? 'طبيب عام' : doctor.specialty),
        secondary: const CircleAvatar(
          child: Icon(Icons.medical_services_outlined),
        ),
      ),
    );
  }

  Widget _buildBookingDetails() {
    return AppCard(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('تفاصيل الموعد',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _chooseDate,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(_selectedDate == null
                ? 'اختر تاريخ الموعد'
                : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
            style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14)),
          ),
          const SizedBox(height: 16),
          const Text('اختر الوقت',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _times.map((time) {
              return ChoiceChip(
                label: Text(time),
                selected: _selectedTime == time,
                onSelected: (_) => setState(() => _selectedTime = time),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'ملاحظات اختيارية',
              hintText: 'اكتب سبب الزيارة أو أي ملاحظة للطبيب',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _isBooking ? null : _book,
            icon: _isBooking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline_rounded),
            label: const Text('تأكيد طلب الحجز'),
          ),
        ],
      ),
    );
  }
}
