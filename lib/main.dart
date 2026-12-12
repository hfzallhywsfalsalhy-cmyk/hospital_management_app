import 'package:flutter/material.dart';
import 'app/app.dart';
import 'data/hospital_repository.dart';
import 'data/local_database.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/patients/patients_screen.dart';
import 'screens/appointments/appointments_screen.dart';
import 'screens/doctors/doctors_screen.dart';
import 'utils/validators.dart';
import 'widgets/app_button.dart';
import 'widgets/loading_view.dart';
import 'models/appointment.dart';
import 'models/doctor.dart';
import 'models/patient.dart';

/// نقطة تشغيل التطبيق: نهيئ Flutter وقاعدة البيانات قبل عرض الواجهة.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabase.instance.init();
  runApp(const HospitalApp(
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: HospitalShell(),
    ),
  ));
}

class HospitalShell extends StatefulWidget {
  const HospitalShell({super.key});

  @override
  State<HospitalShell> createState() => _HospitalShellState();
}

class _HospitalShellState extends State<HospitalShell> {
  // القيم التالية تمثل الحالة التي تعرضها الصفحات في الوقت الحالي.
  final HospitalRepository _repository = HospitalRepository();
  int selectedIndex = 0;
  String patientSearch = '';
  String appointmentFilter = 'الكل';
  bool isLoading = true;

  final List<Patient> patients = [
    const Patient(name: 'أحمد محمد', phone: '050 123 4567', condition: 'فحص عام', age: 34, gender: 'ذكر'),
    const Patient(name: 'فاطمة حسن', phone: '055 321 9087', condition: 'متابعة أسنان', age: 29, gender: 'أنثى'),
    const Patient(name: 'محمد عبدالله', phone: '053 778 1122', condition: 'فحص عيون', age: 46, gender: 'ذكر'),
    const Patient(name: 'نورة خالد', phone: '056 441 2233', condition: 'تحاليل دورية', age: 38, gender: 'أنثى'),
  ];

  final List<Appointment> appointments = [
    Appointment(patient: 'أحمد محمد', doctor: 'د. سارة علي', specialty: 'باطنية', time: '09:00 ص', status: 'مؤكد'),
    Appointment(patient: 'فاطمة حسن', doctor: 'د. خالد عمر', specialty: 'أسنان', time: '10:30 ص', status: 'انتظار'),
    Appointment(patient: 'محمد عبدالله', doctor: 'د. ريم صالح', specialty: 'عيون', time: '12:00 م', status: 'مؤكد'),
    Appointment(patient: 'نورة خالد', doctor: 'د. مازن أحمد', specialty: 'جلدية', time: '01:30 م', status: 'مؤكد'),
  ];

  /// بيانات الأطباء التجريبية الحالية، وستنتقل لاحقًا إلى التخزين المحلي.
  final List<Doctor> doctors = [
    Doctor(name: 'د. سارة علي', specialty: 'باطنية', status: 'متاحة', icon: Icons.favorite_outline),
    Doctor(name: 'د. خالد عمر', specialty: 'أسنان', status: 'في عيادته', icon: Icons.health_and_safety_outlined),
    Doctor(name: 'د. ريم صالح', specialty: 'عيون', status: 'متاحة', icon: Icons.visibility_outlined),
    Doctor(name: 'د. مازن أحمد', specialty: 'جلدية', status: 'في إجازة', icon: Icons.face_retouching_natural),
  ];

  final List<String> sections = const ['الرئيسية', 'المرضى', 'الأطباء', 'المواعيد'];

  /// نقرأ البيانات المحفوظة مباشرة بعد إنشاء الشاشة.
  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final savedPatients = await _repository.loadPatients();
    final savedAppointments = await _repository.loadAppointments();
    final savedDoctors = await _repository.loadDoctors();

    if (!mounted) return;
    // عند وجود بيانات سابقة نستبدل البيانات التجريبية بها.
    if (savedPatients != null || savedAppointments != null) {
      setState(() {
        if (savedPatients != null) {
          patients
            ..clear()
            ..addAll(savedPatients);
        }
        if (savedAppointments != null) {
          appointments
            ..clear()
            ..addAll(savedAppointments);
        }
        if (savedDoctors != null) {
          doctors
            ..clear()
            ..addAll(savedDoctors);
        }
        isLoading = false;
      });
      // إذا كانت البيانات أقدم من مرحلة تخزين الأطباء، ننشئ المفتاح الآن.
      if (savedDoctors == null) await _saveDoctors();
      return;
    }

    // أول تشغيل: نحفظ البيانات التجريبية كنقطة بداية محلية.
    await _saveAllData();
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _saveAllData() async {
    await Future.wait([
      _repository.savePatients(patients),
      _repository.saveAppointments(appointments),
      _repository.saveDoctors(doctors),
    ]);
  }

  Future<void> _savePatients() async {
    await _repository.savePatients(patients);
  }

  Future<void> _saveAppointments() async {
    await _repository.saveAppointments(appointments);
  }

  /// يحفظ قائمة الأطباء بعد تحميلها أو تعديلها مستقبلًا.
  Future<void> _saveDoctors() async {
    await _repository.saveDoctors(doctors);
  }

  @override
  Widget build(BuildContext context) {
    // ننتظر انتهاء فتح قاعدة البيانات قبل رسم الصفحات الرئيسية.
    if (isLoading) {
      return const Scaffold(body: LoadingView());
    }

    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          DashboardScreen(
            patientCount: patients.length,
            appointmentCount: appointments.length,
            onNavigate: (index) => setState(() => selectedIndex = index),
            appointments: appointments,
          ),
          PatientsScreen(
            patients: patients,
            search: patientSearch,
            onSearchChanged: (value) => setState(() => patientSearch = value),
            onAddPatient: _showAddPatientDialog,
            onEditPatient: _showEditPatientDialog,
            onDeletePatient: _deletePatient,
          ),
          DoctorsScreen(
            doctors: doctors,
            onAddDoctor: _showAddDoctorDialog,
            onEditDoctor: _showEditDoctorDialog,
            onDeleteDoctor: _deleteDoctor,
          ),
          AppointmentsScreen(
            appointments: appointments,
            filter: appointmentFilter,
            onFilterChanged: (value) => setState(() => appointmentFilter = value),
            onStatusChanged: (appointment, status) {
              setState(() => appointment.status = status);
              _saveAppointments();
            },
            onAddAppointment: _showAddAppointmentDialog,
            onEditAppointment: _showEditAppointmentDialog,
            onDeleteAppointment: _deleteAppointment,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'المرضى'),
          NavigationDestination(icon: Icon(Icons.medical_services_outlined), selectedIcon: Icon(Icons.medical_services), label: 'الأطباء'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'المواعيد'),
        ],
      ),
      floatingActionButton: selectedIndex == 1
          ? FloatingActionButton.extended(onPressed: _showAddPatientDialog, icon: const Icon(Icons.person_add_alt_1), label: const Text('مريض جديد'))
          : selectedIndex == 3
              ? FloatingActionButton.extended(onPressed: _showAddAppointmentDialog, icon: const Icon(Icons.add), label: const Text('موعد جديد'))
              : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      titleSpacing: 20,
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('مستشفى الشفاء', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          Text('نظام الإدارة الطبي', style: TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'الإشعارات',
          onPressed: () => _showMessage('لا توجد إشعارات جديدة'),
          icon: Badge(label: const Text('2'), child: const Icon(Icons.notifications_none_rounded)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFE0F2F1),
            child: Text('م', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawer() {
    final icons = [Icons.dashboard_outlined, Icons.people_outline, Icons.medical_services_outlined, Icons.calendar_month_outlined];
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF087F8C)),
            accountName: const Text('مستشفى الشفاء', style: TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: const Text('لوحة الإدارة الطبية'),
            currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.local_hospital, color: Color(0xFF087F8C), size: 30)),
          ),
          for (var i = 0; i < sections.length; i++)
            ListTile(
              leading: Icon(icons[i]),
              title: Text(sections[i]),
              selected: selectedIndex == i,
              selectedColor: const Color(0xFF087F8C),
              onTap: () {
                setState(() => selectedIndex = i);
                Navigator.pop(context);
              },
            ),
          const Divider(height: 28),
          ListTile(leading: const Icon(Icons.settings_outlined), title: const Text('الإعدادات'), onTap: () => _showMessage('الإعدادات ستكون متاحة مع ربط Firebase')),
          ListTile(leading: const Icon(Icons.help_outline), title: const Text('المساعدة'), onTap: () => _showMessage('تواصل مع مسؤول النظام للمساعدة')),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
  }

  /// يفتح نموذج المريض في وضع الإضافة أو التعديل حسب قيمة `patient`.
  void _showPatientDialog({Patient? patient}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: patient?.name ?? '');
    final phoneController = TextEditingController(text: patient?.phone ?? '');
    final ageController = TextEditingController(text: patient?.age.toString() ?? '');
    final conditionController = TextEditingController(text: patient?.condition ?? '');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(patient == null ? 'إضافة مريض جديد' : 'تعديل بيانات المريض'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: nameController, validator: AppValidators.name, decoration: const InputDecoration(labelText: 'اسم المريض', prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 12),
            TextFormField(controller: phoneController, validator: AppValidators.phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال', prefixIcon: Icon(Icons.phone_outlined))),
            const SizedBox(height: 12),
            TextFormField(controller: ageController, validator: AppValidators.age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمر', prefixIcon: Icon(Icons.cake_outlined))),
            const SizedBox(height: 12),
            TextFormField(controller: conditionController, decoration: const InputDecoration(labelText: 'سبب الزيارة', prefixIcon: Icon(Icons.notes_outlined))),
          ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          AppButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final updatedPatient = Patient(
                name: nameController.text.trim(),
                phone: phoneController.text.trim(),
                condition: conditionController.text.trim().isEmpty ? 'غير محدد' : conditionController.text.trim(),
                age: int.tryParse(ageController.text) ?? 0,
                gender: patient?.gender ?? 'غير محدد',
              );
              setState(() {
                if (patient == null) {
                  patients.add(updatedPatient);
                } else {
                  final index = patients.indexOf(patient);
                  if (index >= 0) patients[index] = updatedPatient;
                }
              });
              _savePatients();
              Navigator.pop(dialogContext);
              _showMessage(patient == null ? 'تمت إضافة المريض بنجاح' : 'تم تحديث بيانات المريض');
            },
            label: 'حفظ',
          ),
        ],
      ),
    );
  }

  /// يفتح نموذج إضافة المريض مع قيم فارغة.
  void _showAddPatientDialog() => _showPatientDialog();

  /// يفتح نموذج تعديل بيانات المريض المحدد.
  void _showEditPatientDialog(Patient patient) => _showPatientDialog(patient: patient);

  /// يطلب تأكيد الحذف قبل إزالة المريض من القائمة والتخزين المحلي.
  Future<void> _deletePatient(Patient patient) async {
    final confirmed = await _confirmDelete('حذف المريض', 'هل تريد حذف ${patient.name}؟');
    if (!confirmed || !mounted) return;
    setState(() {
      patients.remove(patient);
      // لا نترك مواعيد تشير إلى مريض لم يعد موجودًا في النظام.
      appointments.removeWhere((appointment) => appointment.patient == patient.name);
    });
    await Future.wait([_savePatients(), _saveAppointments()]);
    _showMessage('تم حذف المريض');
  }

  /// يفتح نموذج الموعد في وضع الإضافة أو التعديل حسب قيمة `appointment`.
  void _showAppointmentDialog({Appointment? appointment}) {
    final formKey = GlobalKey<FormState>();
    String? selectedPatient = appointment?.patient ?? (patients.isEmpty ? null : patients.first.name);
    final doctorController = TextEditingController(text: appointment?.doctor ?? 'د. سارة علي');
    final specialtyController = TextEditingController(text: appointment?.specialty ?? 'باطنية');
    final timeController = TextEditingController(text: appointment?.time ?? '09:00 ص');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(appointment == null ? 'حجز موعد جديد' : 'تعديل الموعد'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(value: selectedPatient, decoration: const InputDecoration(labelText: 'المريض', prefixIcon: Icon(Icons.person_outline)), items: patients.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name))).toList(), onChanged: (value) => setDialogState(() => selectedPatient = value)),
              const SizedBox(height: 12),
              TextFormField(controller: doctorController, validator: (value) => AppValidators.requiredText(value, label: 'اسم الطبيب'), decoration: const InputDecoration(labelText: 'الطبيب', prefixIcon: Icon(Icons.medical_services_outlined))),
              const SizedBox(height: 12),
              TextFormField(controller: specialtyController, validator: (value) => AppValidators.requiredText(value, label: 'التخصص'), decoration: const InputDecoration(labelText: 'التخصص', prefixIcon: Icon(Icons.local_hospital_outlined))),
              const SizedBox(height: 12),
              TextFormField(controller: timeController, validator: (value) => AppValidators.requiredText(value, label: 'الوقت'), decoration: const InputDecoration(labelText: 'الوقت', prefixIcon: Icon(Icons.access_time))),
            ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            AppButton(
              onPressed: () {
                if (selectedPatient == null || !formKey.currentState!.validate()) return;
                final updatedAppointment = Appointment(
                  patient: selectedPatient!,
                  doctor: doctorController.text.trim(),
                  specialty: specialtyController.text.trim(),
                  time: timeController.text.trim(),
                  status: appointment?.status ?? 'انتظار',
                );
                setState(() {
                  if (appointment == null) {
                    appointments.add(updatedAppointment);
                  } else {
                    final index = appointments.indexOf(appointment);
                    if (index >= 0) appointments[index] = updatedAppointment;
                  }
                });
                _saveAppointments();
                Navigator.pop(dialogContext);
                _showMessage(appointment == null ? 'تم حجز الموعد بنجاح' : 'تم تحديث الموعد');
              },
              label: appointment == null ? 'حجز الموعد' : 'حفظ التعديل',
            ),
          ],
        ),
      ),
    );
  }

  /// يفتح نموذج إضافة موعد بقيم البداية الافتراضية.
  void _showAddAppointmentDialog() => _showAppointmentDialog();

  /// يفتح نموذج تعديل الموعد المحدد.
  void _showEditAppointmentDialog(Appointment appointment) => _showAppointmentDialog(appointment: appointment);

  /// يطلب تأكيد الحذف قبل إزالة الموعد من القائمة والتخزين المحلي.
  Future<void> _deleteAppointment(Appointment appointment) async {
    final confirmed = await _confirmDelete('حذف الموعد', 'هل تريد حذف موعد ${appointment.patient}؟');
    if (!confirmed || !mounted) return;
    setState(() => appointments.remove(appointment));
    await _saveAppointments();
    _showMessage('تم حذف الموعد');
  }

  /// يفتح نموذج الطبيب في وضع الإضافة أو التعديل.
  void _showDoctorDialog({Doctor? doctor}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: doctor?.name ?? '');
    final specialtyController = TextEditingController(text: doctor?.specialty ?? '');
    var selectedStatus = doctor?.status ?? 'متاحة';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(doctor == null ? 'إضافة طبيب جديد' : 'تعديل بيانات الطبيب'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  validator: AppValidators.name,
                  decoration: const InputDecoration(
                    labelText: 'اسم الطبيب',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: specialtyController,
                  validator: (value) => AppValidators.requiredText(value, label: 'التخصص'),
                  decoration: const InputDecoration(
                    labelText: 'التخصص',
                    prefixIcon: Icon(Icons.local_hospital_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'الحالة',
                    prefixIcon: Icon(Icons.circle_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'متاحة', child: Text('متاحة')),
                    DropdownMenuItem(value: 'في عيادته', child: Text('في عيادته')),
                    DropdownMenuItem(value: 'في إجازة', child: Text('في إجازة')),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => selectedStatus = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            AppButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final updatedDoctor = Doctor(
                  name: nameController.text.trim(),
                  specialty: specialtyController.text.trim(),
                  status: selectedStatus,
                  icon: doctor?.icon ?? Icons.medical_services_outlined,
                );
                setState(() {
                  if (doctor == null) {
                    doctors.add(updatedDoctor);
                  } else {
                    final index = doctors.indexOf(doctor);
                    if (index >= 0) doctors[index] = updatedDoctor;
                  }
                });
                _saveDoctors();
                Navigator.pop(dialogContext);
                _showMessage(doctor == null ? 'تمت إضافة الطبيب' : 'تم تحديث بيانات الطبيب');
              },
              label: doctor == null ? 'حفظ' : 'حفظ التعديل',
            ),
          ],
        ),
      ),
    );
  }

  /// يفتح نموذج إضافة طبيب جديد.
  void _showAddDoctorDialog() => _showDoctorDialog();

  /// يفتح نموذج تعديل الطبيب المحدد.
  void _showEditDoctorDialog(Doctor doctor) => _showDoctorDialog(doctor: doctor);

  /// يحذف الطبيب بعد تأكيد المستخدم ويحفظ القائمة محليًا.
  Future<void> _deleteDoctor(Doctor doctor) async {
    final confirmed = await _confirmDelete('حذف الطبيب', 'هل تريد حذف ${doctor.name}؟');
    if (!confirmed || !mounted) return;
    setState(() => doctors.remove(doctor));
    await _saveDoctors();
    _showMessage('تم حذف الطبيب');
  }

  /// يعرض نافذة تأكيد موحدة للعمليات التي تحذف بيانات محلية.
  Future<bool> _confirmDelete(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
