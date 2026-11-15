import 'package:flutter/material.dart';

void main() {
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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F8C)),
        scaffoldBackgroundColor: const Color(0xFFF5F8FA),
        fontFamily: 'Arial',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HospitalDashboard(),
      ),
    );
  }
}

class HospitalDashboard extends StatefulWidget {
  const HospitalDashboard({super.key});

  @override
  State<HospitalDashboard> createState() => _HospitalDashboardState();
}

class _HospitalDashboardState extends State<HospitalDashboard> {
  int selectedIndex = 0;
  final List<String> sections = ['الرئيسية', 'المرضى', 'الأطباء', 'المواعيد'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('مستشفى الشفاء', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('نظام الإدارة الطبي', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: CircleAvatar(child: Text('م')),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'المرضى'),
          NavigationDestination(icon: Icon(Icons.medical_services_outlined), label: 'الأطباء'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'المواعيد'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (selectedIndex != 0) {
      return Center(
        child: Text('قسم ${sections[selectedIndex]} قيد التطوير', style: const TextStyle(fontSize: 20)),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('مرحباً بك، مدير النظام', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text('إليك ملخص العمل اليومي في المستشفى', style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 22),
        Wrap(spacing: 12, runSpacing: 12, children: const [
          _StatCard(title: 'إجمالي المرضى', value: '1,248', icon: Icons.people, color: Color(0xFF087F8C)),
          _StatCard(title: 'مواعيد اليوم', value: '36', icon: Icons.calendar_today, color: Color(0xFF6C63FF)),
          _StatCard(title: 'الأطباء المناوبون', value: '18', icon: Icons.medical_services, color: Color(0xFFE58F00)),
          _StatCard(title: 'أسرة متاحة', value: '42', icon: Icons.bed, color: Color(0xFF2A9D8F)),
        ]),
        const SizedBox(height: 28),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('مواعيد اليوم', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          TextButton(onPressed: () => setState(() => selectedIndex = 3), child: const Text('عرض الكل')),
        ]),
        const SizedBox(height: 8),
        const _AppointmentTile(time: '09:00 ص', patient: 'أحمد محمد', doctor: 'د. سارة علي', specialty: 'باطنية', status: 'مؤكد'),
        const _AppointmentTile(time: '10:30 ص', patient: 'فاطمة حسن', doctor: 'د. خالد عمر', specialty: 'أسنان', status: 'انتظار'),
        const _AppointmentTile(time: '12:00 م', patient: 'محمد عبدالله', doctor: 'د. ريم صالح', specialty: 'عيون', status: 'مؤكد'),
        const SizedBox(height: 24),
        const Text('إجراءات سريعة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _QuickAction(icon: Icons.person_add_alt_1, label: 'إضافة مريض', onTap: () {})),
          const SizedBox(width: 12),
          Expanded(child: _QuickAction(icon: Icons.add_circle_outline, label: 'حجز موعد', onTap: () {})),
        ]),
      ],
    );
  }

  Widget _buildDrawer() => Drawer(
        child: ListView(padding: EdgeInsets.zero, children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF087F8C)),
            accountName: const Text('مستشفى الشفاء', style: TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: const Text('لوحة الإدارة'),
            currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.local_hospital, color: Color(0xFF087F8C))),
          ),
          for (var i = 0; i < sections.length; i++)
            ListTile(leading: Icon([Icons.dashboard_outlined, Icons.people_outline, Icons.medical_services_outlined, Icons.calendar_month_outlined][i]), title: Text(sections[i]), selected: selectedIndex == i, onTap: () { setState(() => selectedIndex = i); Navigator.pop(context); }),
          const Divider(),
          const ListTile(leading: Icon(Icons.settings_outlined), title: Text('الإعدادات')),
          const ListTile(leading: Icon(Icons.help_outline), title: Text('المساعدة')),
        ]),
      );
}

class _StatCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => SizedBox(width: 165, child: Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [CircleAvatar(backgroundColor: color.withOpacity(.12), child: Icon(icon, color: color)), const SizedBox(height: 14), Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12))])));
}

class _AppointmentTile extends StatelessWidget {
  final String time, patient, doctor, specialty, status;
  const _AppointmentTile({required this.time, required this.patient, required this.doctor, required this.specialty, required this.status});
  @override
  Widget build(BuildContext context) => Card(elevation: 0, margin: const EdgeInsets.only(bottom: 10), child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xFFE0F2F1), child: const Icon(Icons.person, color: Color(0xFF087F8C))), title: Text(patient, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('$doctor • $specialty'), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text(time, style: const TextStyle(fontWeight: FontWeight.bold)), Text(status, style: TextStyle(fontSize: 12, color: status == 'مؤكد' ? Colors.green : Colors.orange))])));
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(onPressed: onTap, icon: Icon(icon), label: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(label)));
}
