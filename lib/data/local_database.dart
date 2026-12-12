import 'package:hive_ce_flutter/hive_flutter.dart';

/// مخزن محلي بسيط يعمل على الهاتف وسطح المكتب والويب.
/// تُحفظ بيانات النموذج الأولي داخل جهاز المستخدم فقط.
class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();
  static const _boxName = 'hospital_data';

  /// أسماء السجلات الرئيسية داخل صندوق Hive.
  /// وضعها هنا يمنع اختلاف النص بين ملفات القراءة والحفظ.
  static const patientsKey = 'patients';
  static const appointmentsKey = 'appointments';
  static const doctorsKey = 'doctors';

  late Box<dynamic> _box;

  /// يهيئ مسار التخزين المناسب للنظام ثم يفتح صندوق التطبيق.
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<dynamic>(_boxName);
  }

  /// يقرأ قائمة خرائط من Hive، ويعيد null إذا لم تُحفظ القائمة من قبل.
  Future<List<Map<String, dynamic>>?> readList(String key) async {
    final value = _box.get(key);
    if (value is! List) return null;

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  /// يحفظ القائمة وينتظر تفريغ الكتابة حتى لا تضيع عند إغلاق التطبيق.
  Future<void> writeList(String key, List<Map<String, dynamic>> value) async {
    await _box.put(key, value);
    await _box.flush();
  }
}
