import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app/app.dart';
import 'app/app_theme.dart';
import 'data/hospital_repository.dart';
import 'data/local_database.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/patients/patients_screen.dart';
import 'screens/appointments/appointments_screen.dart';
import 'screens/admin/admin_approvals_screen.dart';
import 'screens/doctors/doctors_screen.dart';
import 'screens/reports/reports_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'services/auth_service.dart';
import 'utils/validators.dart';
import 'widgets/app_confirm_dialog.dart';
import 'widgets/app_gradient_button.dart';
import 'widgets/loading_view.dart';
import 'models/appointment.dart';
import 'models/doctor.dart';
import 'models/patient.dart';

/// نقطة تشغيل التطبيق: نهيئ Flutter وFirebase وقاعدة البيانات قبل عرض الواجهة.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Firebase على المنصات المدعومة فقط مع السماح بالتشغيل المحلي عند غيرها.
  var firebaseEnabled = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseEnabled = true;
  } on UnsupportedError catch (error) {
    debugPrint('Firebase غير مهيأ لهذه المنصة: $error');
  } catch (error) {
    debugPrint('تعذرت تهيئة Firebase: $error');
  }

  // تهيئة قاعدة البيانات المحلية
  await LocalDatabase.instance.init();

  runApp(HospitalApp(
    requireAuth: firebaseEnabled,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: HospitalShell(firebaseEnabled: firebaseEnabled),
    ),
  ));
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class HospitalShell extends StatefulWidget {
  const HospitalShell({
    this.firebaseEnabled = false,
    super.key,
  });

  /// يحدد ما إذا كانت خدمات Firebase (المصادقة والمزامنة) مفعلة.
  final bool firebaseEnabled;

  @override
  State<HospitalShell> createState() => _HospitalShellState();
}

class _HospitalShellState extends State<HospitalShell> {
  // القيم التالية تمثل الحالة التي تعرضها الصفحات في الوقت الحالي.
  late final HospitalRepository _repository;
  final AuthService _authService = AuthService();
  int selectedIndex = 0;
  String patientSearch = '';
  String appointmentFilter = 'الكل';
  bool isLoading = true;
  bool isSyncing = false;

  final List<Patient> patients = [
    const Patient(
      id: 'patient_001',
      name: 'أحمد محمد',
      phone: '050 123 4567',
      condition: 'فحص عام',
      age: 34,
      gender: 'ذكر',
    ),
    const Patient(
      id: 'patient_002',
      name: 'فاطمة حسن',
      phone: '055 321 9087',
      condition: 'متابعة أسنان',
      age: 29,
      gender: 'أنثى',
    ),
    const Patient(
      id: 'patient_003',
      name: 'محمد عبدالله',
      phone: '053 778 1122',
      condition: 'فحص عيون',
      age: 46,
      gender: 'ذكر',
    ),
    const Patient(
      id: 'patient_004',
      name: 'نورة خالد',
      phone: '056 441 2233',
      condition: 'تحاليل دورية',
      age: 38,
      gender: 'أنثى',
    ),
  ];

  final List<Appointment> appointments = [
    Appointment(
        patient: 'أحمد محمد',
        doctor: 'د. سارة علي',
        specialty: 'باطنية',
        time: '09:00 ص',
        status: 'مؤكد'),
    Appointment(
        patient: 'فاطمة حسن',
        doctor: 'د. خالد عمر',
        specialty: 'أسنان',
        time: '10:30 ص',
        status: 'انتظار'),
    Appointment(
        patient: 'محمد عبدالله',
        doctor: 'د. ريم صالح',
        specialty: 'عيون',
        time: '12:00 م',
        status: 'مؤكد'),
    Appointment(
        patient: 'نورة خالد',
        doctor: 'د. مازن أحمد',
        specialty: 'جلدية',
        time: '01:30 م',
        status: 'مؤكد'),
  ];

  /// بيانات الأطباء التجريبية عند أول تشغيل فقط قبل الحفظ في التخزين المحلي.
  final List<Doctor> doctors = [
    const Doctor(
        name: 'د. سارة علي',
        specialty: 'باطنية',
        status: 'متاحة',
        icon: Icons.favorite_outline),
    const Doctor(
        name: 'د. خالد عمر',
        specialty: 'أسنان',
        status: 'في عيادته',
        icon: Icons.health_and_safety_outlined),
    const Doctor(
        name: 'د. ريم صالح',
        specialty: 'عيون',
        status: 'متاحة',
        icon: Icons.visibility_outlined),
    const Doctor(
        name: 'د. مازن أحمد',
        specialty: 'جلدية',
        status: 'في إجازة',
        icon: Icons.face_retouching_natural),
  ];

  static const List<_NavItem> _navItems = [
    _NavItem(
      label: 'الرئيسية',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
    ),
    _NavItem(
      label: 'المرضى',
      icon: Icons.people_outline_rounded,
      selectedIcon: Icons.people_rounded,
    ),
    _NavItem(
      label: 'الأطباء',
      icon: Icons.medical_services_outlined,
      selectedIcon: Icons.medical_services_rounded,
    ),
    _NavItem(
      label: 'المواعيد',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
    ),
    _NavItem(
      label: 'التقارير',
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics_rounded,
    ),
    _NavItem(
      label: 'الموافقات',
      icon: Icons.verified_user_outlined,
      selectedIcon: Icons.verified_user_rounded,
    ),
    _NavItem(
      label: 'الإعدادات',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
    ),
  ];

  /// نقرأ البيانات المحفوظة مباشرة بعد إنشاء الشاشة.
  @override
  void initState() {
    super.initState();
    _repository = HospitalRepository(
      enableRemoteSync: widget.firebaseEnabled,
    );
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    try {
      final savedPatients = await _repository.loadPatients();
      final savedAppointments = await _repository.loadAppointments();
      final savedDoctors = await _repository.loadDoctors();

      if (!mounted) return;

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
      });

      // نحفظ فقط القوائم غير الموجودة سابقًا حتى لا نستبدل بقية البيانات التجريبية.
      final missingSaves = <Future<void>>[];
      if (savedPatients == null) missingSaves.add(_savePatients());
      if (savedAppointments == null) missingSaves.add(_saveAppointments());
      if (savedDoctors == null) missingSaves.add(_saveDoctors());
      await Future.wait(missingSaves);

      // مزامنة المرضى مع Firestore في الخلفية بعد عرض البيانات المحلية.
      if (widget.firebaseEnabled) {
        _syncPatientsWithCloud();
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
            'تعذر تحميل البيانات المحفوظة، سيتم استخدام البيانات التجريبية');
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  /// يزامن قائمة المرضى الحالية مع Firestore دون تعطيل العمل دون إنترنت.
  Future<void> _syncPatientsWithCloud({bool showFeedback = false}) async {
    if (!widget.firebaseEnabled || isSyncing) return;

    setState(() => isSyncing = true);
    try {
      final merged = await _repository.syncPatients(List<Patient>.from(patients));
      if (!mounted) return;
      setState(() {
        patients
          ..clear()
          ..addAll(merged);
      });
      if (showFeedback) {
        _showMessage('تمت مزامنة بيانات المرضى بنجاح', isSuccess: true);
      }
    } catch (_) {
      if (mounted && showFeedback) {
        _showMessage('تعذرت المزامنة مع السحابة، تحقق من اتصال الإنترنت');
      }
    } finally {
      if (mounted) setState(() => isSyncing = false);
    }
  }

  Future<void> _savePatients() async {
    try {
      await _repository.savePatients(patients);
    } catch (_) {
      if (mounted) _showMessage('تعذر حفظ بيانات المرضى على هذا الجهاز');
    }
  }

  Future<void> _saveAppointments() async {
    try {
      await _repository.saveAppointments(appointments);
    } catch (_) {
      if (mounted) _showMessage('تعذر حفظ بيانات المواعيد على هذا الجهاز');
    }
  }

  /// يحفظ قائمة الأطباء بعد تحميلها أو تعديلها.
  Future<void> _saveDoctors() async {
    try {
      await _repository.saveDoctors(doctors);
    } catch (_) {
      if (mounted) _showMessage('تعذر حفظ بيانات الأطباء على هذا الجهاز');
    }
  }

  String? get _currentUserEmail {
    if (!widget.firebaseEnabled) return null;
    try {
      return _authService.currentUser?.email;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // ننتظر انتهاء فتح قاعدة البيانات قبل رسم الصفحات الرئيسية.
    if (isLoading) {
      return const Scaffold(body: LoadingView());
    }

    final screens = [
      DashboardScreen(
        patientCount: patients.length,
        appointmentCount: appointments.length,
        activeDoctorCount:
            doctors.where((doctor) => doctor.status != 'في إجازة').length,
        onNavigate: (index) => setState(() => selectedIndex = index),
        onAddPatient: _showAddPatientDialog,
        onAddAppointment: _showAddAppointmentDialog,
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
      ReportsScreen(
        patients: patients,
        appointments: appointments,
        doctors: doctors,
      ),
      const AdminApprovalsScreen(),
      SettingsScreen(
        firebaseEnabled: widget.firebaseEnabled,
        isSyncing: isSyncing,
        userEmail: _currentUserEmail,
        onSyncNow: () => _syncPatientsWithCloud(showFeedback: true),
        onLogout: () => _logout(closeDrawer: false),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Scaffold(
          appBar: isDesktop ? null : _buildAppBar(),
          drawer: isDesktop ? null : _buildDrawer(),
          body: Row(
            children: [
              if (isDesktop) _buildSidebar(),
              Expanded(
                child: Column(
                  children: [
                    if (isDesktop) _buildDesktopTopBar(),
                    Expanded(
                      child: IndexedStack(
                        index: selectedIndex,
                        children: screens,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: selectedIndex < 4 ? selectedIndex : 0,
                  onDestinationSelected: (index) =>
                      setState(() => selectedIndex = index),
                  destinations: _navItems
                      .take(4)
                      .map(
                        (item) => NavigationDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(item.selectedIcon),
                          label: item.label,
                        ),
                      )
                      .toList(),
                ),
          floatingActionButton: isDesktop
              ? null
              : selectedIndex == 1
                  ? FloatingActionButton.extended(
                      onPressed: _showAddPatientDialog,
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('مريض جديد'),
                    )
                  : selectedIndex == 3
                      ? FloatingActionButton.extended(
                          onPressed: _showAddAppointmentDialog,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('موعد جديد'),
                        )
                      : null,
        );
      },
    );
  }

  /// شريط علوي أنيق للأجهزة اللوحية وسطح المكتب.
  Widget _buildDesktopTopBar() {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border(bottom: BorderSide(color: AppTheme.borderColor)),
      ),
      child: Row(
        children: [
          Text(
            _navItems[selectedIndex].label,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppTheme.navyColor,
            ),
          ),
          const Spacer(),
          if (widget.firebaseEnabled) ...[
            IconButton(
              tooltip: 'مزامنة المرضى مع السحابة',
              onPressed: isSyncing
                  ? null
                  : () => _syncPatientsWithCloud(showFeedback: true),
              icon: isSyncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.cloud_sync_outlined,
                      color: AppTheme.medicalBlueColor,
                    ),
            ),
            const SizedBox(width: 4),
          ],
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () => _showMessage('لا توجد إشعارات جديدة'),
            icon: Badge(
              backgroundColor: AppTheme.coralColor,
              label: const Text('2'),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppTheme.navyColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.surfaceSoftColor,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 15,
                  backgroundColor: AppTheme.medicalBlueColor,
                  child: Text(
                    'م',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _currentUserEmail ?? 'مدير النظام',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navyColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// شريط جانبي كحلي عصري لسطح المكتب والأجهزة اللوحية.
  Widget _buildSidebar() {
    return Container(
      width: 256,
      decoration: const BoxDecoration(gradient: AppTheme.sidebarGradient),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مستشفى الشفاء',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'نظام الإدارة الطبي',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: _navItems.length,
                itemBuilder: (context, index) {
                  final item = _navItems[index];
                  final isSelected = selectedIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => setState(() => selectedIndex = index),
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient:
                                isSelected ? AppTheme.primaryGradient : null,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected ? item.selectedIcon : item.icon,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.72),
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                item.label,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.80),
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  fontSize: 14.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (widget.firebaseEnabled) ...[
              Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Material(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  child: ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppTheme.coralColor,
                      size: 20,
                    ),
                    title: const Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    onTap: () => _logout(closeDrawer: false),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.local_hospital_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مستشفى الشفاء',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16.5,
                  color: AppTheme.navyColor,
                ),
              ),
              Text(
                'نظام الإدارة الطبي',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMutedColor,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'الإشعارات',
          onPressed: () => _showMessage('لا توجد إشعارات جديدة'),
          icon: Badge(
            backgroundColor: AppTheme.coralColor,
            label: const Text('2'),
            child: const Icon(Icons.notifications_none_rounded),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: CircleAvatar(
            radius: 17,
            backgroundColor: AppTheme.medicalBlueColor,
            child: Text(
              'م',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
            decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.local_hospital_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'مستشفى الشفاء',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _currentUserEmail ?? 'لوحة الإدارة الطبية',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _navItems.length; i++)
            ListTile(
              leading: Icon(
                selectedIndex == i
                    ? _navItems[i].selectedIcon
                    : _navItems[i].icon,
              ),
              title: Text(
                _navItems[i].label,
                style: TextStyle(
                  fontWeight:
                      selectedIndex == i ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              selected: selectedIndex == i,
              selectedColor: AppTheme.medicalBlueColor,
              selectedTileColor:
                  AppTheme.turquoiseColor.withValues(alpha: 0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () {
                setState(() => selectedIndex = i);
                Navigator.pop(context);
              },
            ),
          if (widget.firebaseEnabled) ...[
            const Divider(height: 24),
            ListTile(
              leading: isSyncing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_sync_outlined,
                      color: AppTheme.turquoiseColor),
              title: const Text('مزامنة المرضى مع السحابة'),
              onTap: isSyncing
                  ? null
                  : () {
                      Navigator.pop(context);
                      _syncPatientsWithCloud(showFeedback: true);
                    },
            ),
            ListTile(
              leading: const Icon(
                Icons.logout_rounded,
                color: AppTheme.coralColor,
              ),
              title: const Text(
                'تسجيل الخروج',
                style: TextStyle(
                  color: AppTheme.coralColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () => _logout(closeDrawer: true),
            ),
          ],
        ],
      ),
    );
  }

  /// يسجل خروج المستخدم الحالي بعد تأكيده.
  Future<void> _logout({required bool closeDrawer}) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد تسجيل الخروج من النظام؟',
      confirmLabel: 'خروج',
      icon: Icons.logout_rounded,
      accentColor: AppTheme.coralColor,
    );
    if (!confirmed || !mounted) return;
    if (closeDrawer) {
      Navigator.of(context).pop();
    }
    try {
      await _authService.logout();
    } catch (_) {
      if (mounted) _showMessage('تعذر تسجيل الخروج، حاول مرة أخرى');
    }
  }

  void _showMessage(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            isSuccess ? AppTheme.medicalGreenColor : AppTheme.navyColor,
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle_rounded : Icons.info_outline_rounded,
              color: Colors.white,
              size: 19,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  /// يفتح نموذج المريض في وضع الإضافة أو التعديل حسب قيمة `patient`.
  void _showPatientDialog({Patient? patient}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: patient?.name ?? '');
    final phoneController = TextEditingController(text: patient?.phone ?? '');
    final ageController =
        TextEditingController(text: patient?.age.toString() ?? '');
    final conditionController =
        TextEditingController(text: patient?.condition ?? '');
    var selectedGender =
        (patient?.gender == 'أنثى' || patient?.gender == 'ذكر')
            ? patient!.gender
            : 'ذكر';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              patient == null ? 'إضافة مريض جديد' : 'تعديل بيانات المريض',
            ),
            content: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 320, maxWidth: 420),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        validator: AppValidators.name,
                        decoration: const InputDecoration(
                          labelText: 'اسم المريض',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phoneController,
                        validator: AppValidators.phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم الجوال',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: ageController,
                              validator: AppValidators.age,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'العمر',
                                prefixIcon: Icon(Icons.cake_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedGender,
                              decoration: const InputDecoration(
                                labelText: 'الجنس',
                                prefixIcon: Icon(Icons.wc_rounded),
                              ),
                              items: const [
                                DropdownMenuItem(
                                    value: 'ذكر', child: Text('ذكر')),
                                DropdownMenuItem(
                                    value: 'أنثى', child: Text('أنثى')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() => selectedGender = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: conditionController,
                        decoration: const InputDecoration(
                          labelText: 'سبب الزيارة',
                          prefixIcon:
                              Icon(Icons.medical_information_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              AppGradientButton(
                label: 'حفظ',
                icon: Icons.check_rounded,
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;

                  final updatedPatient = Patient(
                    id: patient?.id ??
                        'patient_${DateTime.now().microsecondsSinceEpoch}',
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                    condition: conditionController.text.trim().isEmpty
                        ? 'غير محدد'
                        : conditionController.text.trim(),
                    age: int.tryParse(ageController.text) ?? 0,
                    gender: selectedGender,
                  );

                  final oldName = patient?.name;
                  var appointmentsRenamed = false;
                  setState(() {
                    if (patient == null) {
                      patients.add(updatedPatient);
                    } else {
                      final index = patients.indexOf(patient);
                      if (index >= 0) patients[index] = updatedPatient;
                      if (oldName != null && oldName != updatedPatient.name) {
                        for (var i = 0; i < appointments.length; i++) {
                          if (appointments[i].patient == oldName) {
                            appointments[i] = appointments[i]
                                .copyWith(patient: updatedPatient.name);
                            appointmentsRenamed = true;
                          }
                        }
                      }
                    }
                  });

                  _savePatients();
                  if (appointmentsRenamed) {
                    _saveAppointments();
                  }
                  _repository.upsertPatientRemote(updatedPatient);
                  Navigator.pop(dialogContext);

                  _showMessage(
                    patient == null
                        ? 'تمت إضافة المريض بنجاح'
                        : 'تم تحديث بيانات المريض بنجاح',
                    isSuccess: true,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddPatientDialog() => _showPatientDialog();

  void _showEditPatientDialog(Patient patient) =>
      _showPatientDialog(patient: patient);

  /// يطلب تأكيد الحذف قبل إزالة المريض من القائمة والتخزين المحلي والسحابي.
  Future<void> _deletePatient(Patient patient) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'حذف المريض',
      message: 'هل تريد حذف ملف ${patient.name} وجميع مواعيده المرتبطة؟',
      confirmLabel: 'حذف',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      patients.remove(patient);
      appointments
          .removeWhere((appointment) => appointment.patient == patient.name);
    });
    await Future.wait([
      _savePatients(),
      _saveAppointments(),
      _repository.deletePatientRemote(patient.id),
    ]);
    _showMessage('تم حذف المريض بنجاح', isSuccess: true);
  }

  /// يفتح نموذج الموعد في وضع الإضافة أو التعديل مع منتقي وقت مريح.
  void _showAppointmentDialog({Appointment? appointment}) {
    if (patients.isEmpty) {
      _showMessage('أضف مريضاً واحداً على الأقل قبل حجز موعد');
      return;
    }

    final formKey = GlobalKey<FormState>();
    String? selectedPatient = appointment?.patient;
    if (selectedPatient == null ||
        !patients.any((p) => p.name == selectedPatient)) {
      selectedPatient = patients.first.name;
    }
    final doctorController = TextEditingController(
      text: appointment?.doctor ??
          (doctors.isNotEmpty ? doctors.first.name : 'د. سارة علي'),
    );
    final specialtyController = TextEditingController(
      text: appointment?.specialty ??
          (doctors.isNotEmpty ? doctors.first.specialty : 'باطنية'),
    );
    final timeController =
        TextEditingController(text: appointment?.time ?? '09:00 ص');

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(appointment == null ? 'حجز موعد جديد' : 'تعديل الموعد'),
            content: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 320, maxWidth: 420),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedPatient,
                        decoration: const InputDecoration(
                          labelText: 'المريض',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        items: patients
                            .map((p) => DropdownMenuItem(
                                value: p.name, child: Text(p.name)))
                            .toList(),
                        onChanged: (value) =>
                            setDialogState(() => selectedPatient = value),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: doctorController,
                        validator: (value) => AppValidators.requiredText(
                          value,
                          label: 'اسم الطبيب',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'الطبيب',
                          prefixIcon: Icon(Icons.medical_services_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: specialtyController,
                        validator: (value) =>
                            AppValidators.requiredText(value, label: 'التخصص'),
                        decoration: const InputDecoration(
                          labelText: 'التخصص',
                          prefixIcon: Icon(Icons.local_hospital_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: timeController,
                        validator: (value) =>
                            AppValidators.requiredText(value, label: 'الوقت'),
                        decoration: InputDecoration(
                          labelText: 'الوقت',
                          prefixIcon: const Icon(Icons.access_time_rounded),
                          suffixIcon: IconButton(
                            tooltip: 'اختيار الوقت',
                            icon: const Icon(Icons.schedule_rounded),
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: dialogContext,
                                initialTime: TimeOfDay.now(),
                              );
                              if (picked != null) {
                                final hour12 = picked.hourOfPeriod == 0
                                    ? 12
                                    : picked.hourOfPeriod;
                                final minute =
                                    picked.minute.toString().padLeft(2, '0');
                                final period =
                                    picked.period == DayPeriod.am ? 'ص' : 'م';
                                setDialogState(() {
                                  timeController.text =
                                      '${hour12.toString().padLeft(2, '0')}:$minute $period';
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              AppGradientButton(
                label: appointment == null ? 'حجز الموعد' : 'حفظ التعديل',
                icon: Icons.check_rounded,
                onPressed: () {
                  if (selectedPatient == null ||
                      !formKey.currentState!.validate()) {
                    return;
                  }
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
                  _showMessage(
                    appointment == null
                        ? 'تم حجز الموعد بنجاح'
                        : 'تم تحديث الموعد بنجاح',
                    isSuccess: true,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddAppointmentDialog() => _showAppointmentDialog();

  void _showEditAppointmentDialog(Appointment appointment) =>
      _showAppointmentDialog(appointment: appointment);

  Future<void> _deleteAppointment(Appointment appointment) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'حذف الموعد',
      message: 'هل تريد حذف موعد ${appointment.patient}؟',
      confirmLabel: 'حذف',
    );
    if (!confirmed || !mounted) return;
    setState(() => appointments.remove(appointment));
    await _saveAppointments();
    _showMessage('تم حذف الموعد بنجاح', isSuccess: true);
  }

  /// يفتح نموذج الطبيب في وضع الإضافة أو التعديل.
  void _showDoctorDialog({Doctor? doctor}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: doctor?.name ?? '');
    final specialtyController =
        TextEditingController(text: doctor?.specialty ?? '');
    var selectedStatus = doctor?.status ?? 'متاحة';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              doctor == null ? 'إضافة طبيب جديد' : 'تعديل بيانات الطبيب',
            ),
            content: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 320, maxWidth: 420),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        validator: AppValidators.name,
                        decoration: const InputDecoration(
                          labelText: 'اسم الطبيب',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: specialtyController,
                        validator: (value) =>
                            AppValidators.requiredText(value, label: 'التخصص'),
                        decoration: const InputDecoration(
                          labelText: 'التخصص',
                          prefixIcon: Icon(Icons.local_hospital_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'الحالة',
                          prefixIcon: Icon(Icons.circle_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'متاحة', child: Text('متاحة')),
                          DropdownMenuItem(
                              value: 'في عيادته', child: Text('في عيادته')),
                          DropdownMenuItem(
                              value: 'في إجازة', child: Text('في إجازة')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => selectedStatus = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              AppGradientButton(
                label: doctor == null ? 'حفظ' : 'حفظ التعديل',
                icon: Icons.check_rounded,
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
                  _showMessage(
                    doctor == null
                        ? 'تمت إضافة الطبيب بنجاح'
                        : 'تم تحديث بيانات الطبيب بنجاح',
                    isSuccess: true,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDoctorDialog() => _showDoctorDialog();

  void _showEditDoctorDialog(Doctor doctor) =>
      _showDoctorDialog(doctor: doctor);

  Future<void> _deleteDoctor(Doctor doctor) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'حذف الطبيب',
      message: 'هل تريد حذف ${doctor.name} من قائمة الأطباء؟',
      confirmLabel: 'حذف',
    );
    if (!confirmed || !mounted) return;
    setState(() => doctors.remove(doctor));
    await _saveDoctors();
    _showMessage('تم حذف الطبيب بنجاح', isSuccess: true);
  }
}
