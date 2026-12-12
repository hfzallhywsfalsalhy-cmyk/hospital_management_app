/// أدوات التحقق من مدخلات النماذج.
///
/// تعيد كل دالة رسالة خطأ عربية عند وجود مشكلة، أو `null` إذا كانت القيمة
/// صحيحة. هذا الشكل مناسب لاستخدامه مباشرة مع `TextFormField.validator`.
class AppValidators {
  AppValidators._();

  /// يتحقق من أن الاسم غير فارغ وطوله مناسب للعرض.
  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'اكتب الاسم أولًا';
    if (text.length < 2) return 'يجب أن يحتوي الاسم على حرفين على الأقل';
    return null;
  }

  /// يتحقق من رقم الهاتف بشكل بسيط وملائم للأرقام المحلية.
  static String? phone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'اكتب رقم الجوال';
    final digits = text.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.length < 7) return 'رقم الجوال قصير جدًا';
    return null;
  }

  /// يتحقق من العمر ويمنع القيم السالبة أو غير المنطقية.
  static String? age(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) return 'اكتب العمر كرقم';
    if (number < 0 || number > 130) return 'اكتب عمرًا بين 0 و130';
    return null;
  }

  /// يتحقق من أن الحقل النصي يحتوي قيمة فعلية.
  static String? requiredText(String? value, {String label = 'الحقل'}) {
    if (value == null || value.trim().isEmpty) return 'اكتب $label';
    return null;
  }
}
