import 'package:flutter/material.dart';
import 'data/local_database.dart';

/// نقطة تشغيل التطبيق: نهيئ Flutter وقاعدة البيانات قبل عرض الواجهة.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabase.instance.init();
  runApp(const HospitalApp());
}

class HospitalApp extends StatelessWidget {
  const HospitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مستشفى الشفاء',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087F8C),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FA),
        fontFamily: 'Arial',
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F9FB),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF087F8C), width: 1.5),
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HospitalShell(),
      ),
    );
  }
}

/// نموذج بيانات المريض المستخدم في قائمة المرضى والمواعيد.
class Patient {
  final String name;
  final String phone;
  final String condition;
  final int age;
  final String gender;

  const Patient({
    required this.name,
    required this.phone,
    required this.condition,
    required this.age,
    required this.gender,
  });
}

/// نموذج بيانات الموعد وحالته الحالية.
class Appointment {
  final String patient;
  final String doctor;
  final String specialty;
  final String time;
  String status;

  Appointment({
    required this.patient,
    required this.doctor,
    required this.specialty,
    required this.time,
    required this.status,
  });
}

// تحويل البيانات القادمة من Hive إلى كائن Patient تستخدمه الواجهات.
Patient _patientFromMap(Map<String, dynamic> map) => Patient(
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      condition: map['condition'] as String? ?? 'غير محدد',
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: map['gender'] as String? ?? 'غير محدد',
    );

Map<String, dynamic> _patientToMap(Patient patient) => {
      'name': patient.name,
      'phone': patient.phone,
      'condition': patient.condition,
      'age': patient.age,
      'gender': patient.gender,
    };

// تحويل الموعد المحفوظ إلى كائن Appointment قابل للعرض والتعديل.
Appointment _appointmentFromMap(Map<String, dynamic> map) => Appointment(
      patient: map['patient'] as String? ?? '',
      doctor: map['doctor'] as String? ?? '',
      specialty: map['specialty'] as String? ?? '',
      time: map['time'] as String? ?? '',
      status: map['status'] as String? ?? 'انتظار',
    );

Map<String, dynamic> _appointmentToMap(Appointment appointment) => {
      'patient': appointment.patient,
      'doctor': appointment.doctor,
      'specialty': appointment.specialty,
      'time': appointment.time,
      'status': appointment.status,
    };

class HospitalShell extends StatefulWidget {
  const HospitalShell({super.key});

  @override
  State<HospitalShell> createState() => _HospitalShellState();
}

class _HospitalShellState extends State<HospitalShell> {
  // القيم التالية تمثل الحالة التي تعرضها الصفحات في الوقت الحالي.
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

  final List<String> sections = const ['الرئيسية', 'المرضى', 'الأطباء', 'المواعيد'];

  /// نقرأ البيانات المحفوظة مباشرة بعد إنشاء الشاشة.
  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final savedPatients = await LocalDatabase.instance.readList('patients');
    final savedAppointments = await LocalDatabase.instance.readList('appointments');

    if (!mounted) return;
    // عند وجود بيانات سابقة نستبدل البيانات التجريبية بها.
    if (savedPatients != null || savedAppointments != null) {
      setState(() {
        if (savedPatients != null) {
          patients
            ..clear()
            ..addAll(savedPatients.map(_patientFromMap));
        }
        if (savedAppointments != null) {
          appointments
            ..clear()
            ..addAll(savedAppointments.map(_appointmentFromMap));
        }
        isLoading = false;
      });
      return;
    }

    // أول تشغيل: نحفظ البيانات التجريبية كنقطة بداية محلية.
    await _saveAllData();
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _saveAllData() async {
    await Future.wait([
      LocalDatabase.instance.writeList('patients', patients.map(_patientToMap).toList()),
      LocalDatabase.instance.writeList('appointments', appointments.map(_appointmentToMap).toList()),
    ]);
  }

  Future<void> _savePatients() async {
    await LocalDatabase.instance.writeList('patients', patients.map(_patientToMap).toList());
  }

  Future<void> _saveAppointments() async {
    await LocalDatabase.instance.writeList('appointments', appointments.map(_appointmentToMap).toList());
  }

  @override
  Widget build(BuildContext context) {
    // ننتظر انتهاء فتح قاعدة البيانات قبل رسم الصفحات الرئيسية.
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          _DashboardPage(
            patientCount: patients.length,
            appointmentCount: appointments.length,
            onNavigate: (index) => setState(() => selectedIndex = index),
            appointments: appointments,
          ),
          _PatientsPage(
            patients: patients,
            search: patientSearch,
            onSearchChanged: (value) => setState(() => patientSearch = value),
            onAddPatient: _showAddPatientDialog,
          ),
          const _DoctorsPage(),
          _AppointmentsPage(
            appointments: appointments,
            filter: appointmentFilter,
            onFilterChanged: (value) => setState(() => appointmentFilter = value),
            onStatusChanged: (appointment, status) {
              setState(() => appointment.status = status);
              _saveAppointments();
            },
            onAddAppointment: _showAddAppointmentDialog,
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

  void _showAddPatientDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final ageController = TextEditingController();
    final conditionController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة مريض جديد'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'اسم المريض', prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 12),
            TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الجوال', prefixIcon: Icon(Icons.phone_outlined))),
            const SizedBox(height: 12),
            TextField(controller: ageController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمر', prefixIcon: Icon(Icons.cake_outlined))),
            const SizedBox(height: 12),
            TextField(controller: conditionController, decoration: const InputDecoration(labelText: 'سبب الزيارة', prefixIcon: Icon(Icons.notes_outlined))),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              setState(() => patients.add(Patient(name: nameController.text.trim(), phone: phoneController.text.trim(), condition: conditionController.text.trim().isEmpty ? 'غير محدد' : conditionController.text.trim(), age: int.tryParse(ageController.text) ?? 0, gender: 'غير محدد')));
              _savePatients();
              Navigator.pop(dialogContext);
              _showMessage('تمت إضافة المريض بنجاح');
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showAddAppointmentDialog() {
    String? selectedPatient = patients.isEmpty ? null : patients.first.name;
    final doctorController = TextEditingController(text: 'د. سارة علي');
    final specialtyController = TextEditingController(text: 'باطنية');
    final timeController = TextEditingController(text: '09:00 ص');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('حجز موعد جديد'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(value: selectedPatient, decoration: const InputDecoration(labelText: 'المريض', prefixIcon: Icon(Icons.person_outline)), items: patients.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name))).toList(), onChanged: (value) => setDialogState(() => selectedPatient = value)),
              const SizedBox(height: 12),
              TextField(controller: doctorController, decoration: const InputDecoration(labelText: 'الطبيب', prefixIcon: Icon(Icons.medical_services_outlined))),
              const SizedBox(height: 12),
              TextField(controller: specialtyController, decoration: const InputDecoration(labelText: 'التخصص', prefixIcon: Icon(Icons.local_hospital_outlined))),
              const SizedBox(height: 12),
              TextField(controller: timeController, decoration: const InputDecoration(labelText: 'الوقت', prefixIcon: Icon(Icons.access_time))),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                if (selectedPatient == null) return;
                setState(() => appointments.add(Appointment(patient: selectedPatient!, doctor: doctorController.text, specialty: specialtyController.text, time: timeController.text, status: 'انتظار')));
                _saveAppointments();
                Navigator.pop(dialogContext);
                _showMessage('تم حجز الموعد بنجاح');
              },
              child: const Text('حجز الموعد'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  final int patientCount;
  final int appointmentCount;
  final List<Appointment> appointments;
  final ValueChanged<int> onNavigate;

  const _DashboardPage({required this.patientCount, required this.appointmentCount, required this.onNavigate, required this.appointments});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF087F8C), Color(0xFF0B5961)]), borderRadius: BorderRadius.circular(24)),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('مرحباً بك، مدير النظام', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text('تابع سير العمل في المستشفى بسهولة اليوم', style: TextStyle(color: Colors.white.withOpacity(.82))), const SizedBox(height: 18), FilledButton.tonal(onPressed: () => onNavigate(1), style: FilledButton.styleFrom(foregroundColor: const Color(0xFF087F8C), backgroundColor: Colors.white), child: const Text('إدارة المرضى'))]),
            const SizedBox(width: 12),
            const Icon(Icons.local_hospital_rounded, color: Colors.white70, size: 68),
          ]),
        ),
        const SizedBox(height: 24),
        const Text('ملخص اليوم', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, children: [
          _StatCard(title: 'إجمالي المرضى', value: '$patientCount', icon: Icons.people, color: const Color(0xFF087F8C)),
          _StatCard(title: 'مواعيد اليوم', value: '$appointmentCount', icon: Icons.calendar_today, color: const Color(0xFF6C63FF)),
          const _StatCard(title: 'الأطباء المناوبون', value: '18', icon: Icons.medical_services, color: Color(0xFFE58F00)),
          const _StatCard(title: 'أسرة متاحة', value: '42', icon: Icons.bed, color: Color(0xFF2A9D8F)),
        ]),
        const SizedBox(height: 26),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('مواعيد اليوم', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), TextButton(onPressed: () => onNavigate(3), child: const Text('عرض الكل'))]),
        const SizedBox(height: 8),
        ...appointments.take(3).map((appointment) => _AppointmentTile(appointment: appointment)),
        const SizedBox(height: 22),
        const Text('إجراءات سريعة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: _QuickAction(icon: Icons.person_add_alt_1, label: 'إضافة مريض', onTap: () => onNavigate(1))), const SizedBox(width: 12), Expanded(child: _QuickAction(icon: Icons.add_circle_outline, label: 'حجز موعد', onTap: () => onNavigate(3)))]),
      ],
    );
  }
}

class _PatientsPage extends StatelessWidget {
  final List<Patient> patients;
  final String search;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onAddPatient;

  const _PatientsPage({required this.patients, required this.search, required this.onSearchChanged, required this.onAddPatient});

  @override
  Widget build(BuildContext context) {
    final filtered = patients.where((p) => p.name.contains(search) || p.phone.contains(search) || p.condition.contains(search)).toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('إدارة المرضى', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text('${patients.length} مرضى مسجلون في النظام', style: TextStyle(color: Colors.grey.shade600)),
      const SizedBox(height: 18),
      TextField(onChanged: onSearchChanged, decoration: const InputDecoration(hintText: 'ابحث باسم المريض أو رقم الجوال', prefixIcon: Icon(Icons.search))),
      const SizedBox(height: 18),
      if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('لا توجد نتائج مطابقة'))),
      ...filtered.map((patient) => _PatientTile(patient: patient)),
      const SizedBox(height: 70),
    ]);
  }
}

class _DoctorsPage extends StatelessWidget {
  const _DoctorsPage();

  @override
  Widget build(BuildContext context) {
    const doctors = [
      ('د. سارة علي', 'باطنية', 'متاحة', Icons.favorite_outline),
      ('د. خالد عمر', 'أسنان', 'في عيادته', Icons.health_and_safety_outlined),
      ('د. ريم صالح', 'عيون', 'متاحة', Icons.visibility_outlined),
      ('د. مازن أحمد', 'جلدية', 'في إجازة', Icons.face_retouching_natural),
    ];
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('الأطباء والعيادات', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text('متابعة حالة الفريق الطبي والتخصصات', style: TextStyle(color: Colors.grey.shade600)),
      const SizedBox(height: 20),
      ...doctors.map((doctor) => Card(margin: const EdgeInsets.only(bottom: 12), child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), leading: CircleAvatar(radius: 25, backgroundColor: const Color(0xFFE0F2F1), child: Icon(doctor.$4, color: const Color(0xFF087F8C))), title: Text(doctor.$1, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(doctor.$2), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text(doctor.$3, style: TextStyle(color: doctor.$3 == 'متاحة' ? Colors.green : Colors.grey, fontSize: 12)), const SizedBox(height: 4), const Icon(Icons.chevron_left, color: Colors.grey)]))),
    ]);
  }
}

class _AppointmentsPage extends StatelessWidget {
  final List<Appointment> appointments;
  final String filter;
  final ValueChanged<String> onFilterChanged;
  final void Function(Appointment, String) onStatusChanged;
  final VoidCallback onAddAppointment;

  const _AppointmentsPage({required this.appointments, required this.filter, required this.onFilterChanged, required this.onStatusChanged, required this.onAddAppointment});

  @override
  Widget build(BuildContext context) {
    final filtered = filter == 'الكل' ? appointments : appointments.where((a) => a.status == filter).toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('المواعيد والحجوزات', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text('إدارة مواعيد المرضى وحالات الحجز', style: TextStyle(color: Colors.grey.shade600)),
      const SizedBox(height: 18),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['الكل', 'مؤكد', 'انتظار'].map((item) => Padding(padding: const EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(item), selected: filter == item, onSelected: (_) => onFilterChanged(item))).toList())),
      const SizedBox(height: 16),
      if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('لا توجد مواعيد في هذا التصنيف'))),
      ...filtered.map((appointment) => _AppointmentTile(appointment: appointment, onStatusChanged: (status) => onStatusChanged(appointment, status))),
      const SizedBox(height: 70),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => SizedBox(width: 165, child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [CircleAvatar(backgroundColor: color.withOpacity(.12), child: Icon(icon, color: color)), const SizedBox(height: 14), Text(value, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12))])));
}

class _PatientTile extends StatelessWidget {
  final Patient patient;
  const _PatientTile({required this.patient});

  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), leading: CircleAvatar(backgroundColor: const Color(0xFFE0F2F1), child: Text(patient.name.substring(0, 1), style: const TextStyle(color: Color(0xFF087F8C), fontWeight: FontWeight.bold))), title: Text(patient.name, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${patient.condition} • ${patient.age} سنة\n${patient.phone}'), isThreeLine: true, trailing: const Icon(Icons.chevron_left, color: Colors.grey)));
}

class _AppointmentTile extends StatelessWidget {
  final Appointment appointment;
  final ValueChanged<String>? onStatusChanged;
  const _AppointmentTile({required this.appointment, this.onStatusChanged});

  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5), leading: CircleAvatar(backgroundColor: const Color(0xFFE0F2F1), child: const Icon(Icons.person, color: Color(0xFF087F8C))), title: Text(appointment.patient, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${appointment.doctor} • ${appointment.specialty}'), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text(appointment.time, style: const TextStyle(fontWeight: FontWeight.bold)), if (onStatusChanged == null) Text(appointment.status, style: TextStyle(fontSize: 12, color: appointment.status == 'مؤكد' ? Colors.green : Colors.orange)) else PopupMenuButton<String>(padding: EdgeInsets.zero, onSelected: onStatusChanged, itemBuilder: (_) => const [PopupMenuItem(value: 'مؤكد', child: Text('تأكيد الموعد')), PopupMenuItem(value: 'انتظار', child: Text('وضع في الانتظار'))], child: Text(appointment.status, style: TextStyle(fontSize: 12, color: appointment.status == 'مؤكد' ? Colors.green : Colors.orange)))])));
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(onPressed: onTap, icon: Icon(icon), label: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(label)));
}
