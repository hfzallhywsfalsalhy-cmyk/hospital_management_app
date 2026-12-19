import 'package:firebase_auth/firebase_auth.dart';

/// خدمة المصادقة وإدارة حسابات المستخدمين.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth;

  final FirebaseAuth? _auth;

  FirebaseAuth get _instance => _auth ?? FirebaseAuth.instance;

  /// المستخدم الحالي.
  User? get currentUser => _instance.currentUser;

  /// يوضح ما إذا كان هناك مستخدم مسجل للدخول حالياً.
  bool get isSignedIn => currentUser != null;

  /// مراقبة حالة تسجيل الدخول.
  Stream<User?> get authStateChanges => _instance.authStateChanges();

  /// إنشاء حساب جديد بالبريد الإلكتروني وكلمة المرور.
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    return await _instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// تسجيل الدخول.
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// تسجيل الخروج.
  Future<void> logout() async {
    await _instance.signOut();
  }
}
