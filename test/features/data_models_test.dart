import 'package:flutter_test/flutter_test.dart';
import 'package:clean_bloc/features/auth/data/models/auth_user_model.dart';
import 'package:clean_bloc/features/auth/data/models/two_factor_setup_model.dart';
import 'package:clean_bloc/features/roles/data/models/role_model.dart';
import 'package:clean_bloc/features/users/data/models/user_model.dart';

void main() {
  group('Authentication API data models', () {
    test('AuthUserModel reads 2FA status', () {
      final model = AuthUserModel.fromJson({
        'id': 1,
        'name': 'Example User',
        'email': 'user@example.com',
        'permissions': [],
        'roles': [],
        'two_factor_enabled': true,
      });

      expect(model.twoFactorEnabled, isTrue);
    });

    test('AuthUserModel recognizes a confirmed timestamp', () {
      final model = AuthUserModel.fromJson({
        'id': 1,
        'name': 'Example User',
        'email': 'user@example.com',
        'permissions': [],
        'roles': [],
        'two_factor_confirmed_at': '2026-11-27T00:00:00Z',
      });

      expect(model.twoFactorEnabled, isTrue);
    });

    test('AuthUserModel builds a name and authorization from /me fields', () {
      final model = AuthUserModel.fromJson({
        'id': 3,
        'first_name': 'Ada',
        'middle_name': 'Byron',
        'last_name': 'Lovelace',
        'email': 'ada@example.com',
        'two_factor_method': 'authenticator',
        'roles': ['access-manager'],
        'permissions': ['roles.manage'],
      });

      expect(model.name, 'Ada Byron Lovelace');
      expect(model.roles, contains('access-manager'));
      expect(model.permissions, contains('roles.manage'));
      expect(model.twoFactorEnabled, isTrue);
    });

    test('user and role models parse proxied relationship lists', () {
      final user = UserModel.fromJson({
        'id': 9,
        'first_name': 'Ada',
        'middle_name': null,
        'last_name': 'Lovelace',
        'email': 'ada@example.com',
        'status': 'active',
        'roles': ['member'],
      });
      final role = RoleModel.fromJson({
        'id': 2,
        'name': 'access-manager',
        'permissions': [
          {'name': 'roles.manage'},
        ],
      });

      expect(user.name, 'Ada Lovelace');
      expect(user.roles, ['member']);
      expect(role.permissions, ['roles.manage']);
    });

    test('TwoFactorSetupModel maps activation details', () {
      final model = TwoFactorSetupModel.fromJson({
        'secret': 'JBSWY3DPEHPK3PXP',
        'otpauth_uri': 'otpauth://totp/Example:user@example.test?secret=ABC',
      });

      expect(model.secret, 'JBSWY3DPEHPK3PXP');
      expect(model.provisioningUri, startsWith('otpauth://totp/'));
    });

    test('TwoFactorSetupModel permits email activation', () {
      final model = TwoFactorSetupModel.fromJson({'method': 'email'});

      expect(model.method, 'email');
      expect(model.secret, isNull);
      expect(model.provisioningUri, isNull);
    });
  });
}
