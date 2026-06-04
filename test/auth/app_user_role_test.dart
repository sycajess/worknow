import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/auth/domain/models/app_user_role.dart';

void main() {
  group('AppUserRole', () {
    test('fromValue parses worker and employer', () {
      expect(AppUserRole.fromValue('worker'), AppUserRole.worker);
      expect(AppUserRole.fromValue('employer'), AppUserRole.employer);
    });

    test('fromValue supports admin and rejects unknown', () {
      expect(AppUserRole.fromValue('admin'), AppUserRole.admin);
      expect(() => AppUserRole.fromValue('unknown'), throwsArgumentError);
    });

    test('value roundtrips', () {
      expect(
        AppUserRole.fromValue(AppUserRole.worker.value),
        AppUserRole.worker,
      );
    });
  });
}
