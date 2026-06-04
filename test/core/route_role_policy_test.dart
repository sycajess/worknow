import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/core/routing/route_role_policy.dart';
import 'package:worknow/features/auth/domain/models/app_user_role.dart';

void main() {
  group('RouteRolePolicy', () {
    test('worker routes reject employer role', () {
      expect(
        RouteRolePolicy.isRoleAllowedForPath(
          AppUserRole.employer,
          '/worker/profile',
        ),
        isFalse,
      );
    });

    test('worker routes allow worker role', () {
      expect(
        RouteRolePolicy.isRoleAllowedForPath(
          AppUserRole.worker,
          '/worker/profile',
        ),
        isTrue,
      );
    });

    test('neutral paths allow any role', () {
      expect(
        RouteRolePolicy.isRoleAllowedForPath(
          AppUserRole.worker,
          '/notifications',
        ),
        isTrue,
      );
      expect(
        RouteRolePolicy.isRoleAllowedForPath(
          AppUserRole.employer,
          '/notifications',
        ),
        isTrue,
      );
    });
  });
}
