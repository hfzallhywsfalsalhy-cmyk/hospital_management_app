import 'package:flutter_test/flutter_test.dart';

import '../lib/models/user_profile.dart';

void main() {
  group('UserProfile', () {
    test('يحافظ على الدور والحالة عند التحويل إلى Map', () {
      const profile = UserProfile(
        uid: 'user-1',
        fullName: 'طبيب تجريبي',
        email: 'doctor@example.com',
        role: UserRole.doctor,
        status: AccountStatus.pending,
        specialty: 'باطنية',
      );

      final restored = UserProfile.fromMap(
        profile.toMap(includeDates: false),
      );

      expect(restored.uid, 'user-1');
      expect(restored.role, UserRole.doctor);
      expect(restored.status, AccountStatus.pending);
      expect(restored.specialty, 'باطنية');
    });

    test('يستخدم قيمًا آمنة عند غياب الدور والحالة', () {
      final profile = UserProfile.fromMap({
        'uid': 'user-2',
        'fullName': 'مستخدم جديد',
        'email': 'user@example.com',
      });

      expect(profile.role, UserRole.patient);
      expect(profile.status, AccountStatus.pending);
    });
  });
}
