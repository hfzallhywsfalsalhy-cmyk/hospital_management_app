import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/account_service.dart';
import '../../widgets/app_gradient_button.dart';

/// شاشة إنشاء حساب جديد لطبيب أو مريض.
///
/// ينشئ الحساب في Firebase Authentication ويحفظ ملفًا بحالة انتظار،
/// لذلك لا يستطيع المستخدم الوصول إلى لوحة النظام قبل موافقة المالك.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _passwordController = TextEditingController();
  final _accountService = AccountService();

  UserRole _selectedRole = UserRole.patient;
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _specialtyController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _accountService.register(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        role: _selectedRole,
        phone: _phoneController.text,
        specialty: _specialtyController.text,
      );
      // يتولى AccountGate عرض شاشة الانتظار بعد تغير حالة Firebase Auth.
    } on FirebaseAuthException catch (error) {
      if (mounted) _showMessage(_authErrorMessage(error.code));
    } catch (_) {
      if (mounted) _showMessage('تعذر إنشاء الحساب، حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textDirection: TextDirection.rtl)),
    );
  }

  String _authErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'هذا البريد مستخدم من قبل.';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'weak-password':
        return 'كلمة المرور ضعيفة، استخدم 6 أحرف على الأقل.';
      case 'network-request-failed':
        return 'تحقق من اتصال الإنترنت.';
      default:
        return 'تعذر إنشاء الحساب، حاول مرة أخرى.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Card(
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Icon(Icons.person_add_alt_1_rounded,
                                size: 48, color: AppTheme.primaryColor),
                            const SizedBox(height: 12),
                            const Text('إنشاء حساب جديد',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 6),
                            const Text(
                              'سيتم مراجعة طلبك من مسؤول النظام قبل تفعيل الحساب.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            SegmentedButton<UserRole>(
                              segments: const [
                                ButtonSegment(
                                  value: UserRole.patient,
                                  label: Text('مريض'),
                                  icon: Icon(Icons.person_outline),
                                ),
                                ButtonSegment(
                                  value: UserRole.doctor,
                                  label: Text('طبيب'),
                                  icon: Icon(Icons.medical_services_outlined),
                                ),
                              ],
                              selected: {_selectedRole},
                              onSelectionChanged: (value) => setState(
                                () => _selectedRole = value.first,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _field(_nameController, 'الاسم الكامل', Icons.person),
                            const SizedBox(height: 14),
                            _field(_emailController, 'البريد الإلكتروني',
                                Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress),
                            const SizedBox(height: 14),
                            _field(_phoneController, 'رقم الهاتف', Icons.phone,
                                keyboardType: TextInputType.phone),
                            if (_selectedRole == UserRole.doctor) ...[
                              const SizedBox(height: 14),
                              _field(_specialtyController, 'التخصص الطبي',
                                  Icons.local_hospital_outlined),
                            ],
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'كلمة المرور',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() =>
                                      _obscurePassword = !_obscurePassword),
                                  icon: Icon(_obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.length < 6) {
                                  return 'استخدم 6 أحرف على الأقل';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            AppGradientButton(
                              label: 'إرسال طلب التسجيل',
                              icon: Icons.send_rounded,
                              isLoading: _isLoading,
                              onPressed: _register,
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('لدي حساب بالفعل - تسجيل الدخول'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return 'هذا الحقل مطلوب';
        if (label == 'البريد الإلكتروني' && !value.contains('@')) {
          return 'أدخل بريدًا إلكترونيًا صحيحًا';
        }
        return null;
      },
    );
  }
}
