import 'package:clean_bloc/core/routing/route_redirect.dart';
import 'package:clean_bloc/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const member = AuthUser(
    id: '1',
    name: 'Member',
    email: 'member@example.com',
    permissions: {'users.view'},
    roles: {'member'},
  );

  test('restoring a session preserves a protected deep link', () {
    expect(
      resolveAppRedirect(
        restoringSession: true,
        user: null,
        path: '/users/4/edit',
      ),
      '/loading?from=%2Fusers%2F4%2Fedit',
    );
    expect(
      resolveAppRedirect(
        restoringSession: false,
        user: member,
        path: '/loading',
        pendingPath: '/users/4/edit',
      ),
      '/users/4/edit',
    );
  });

  test('loading redirect rejects external destinations', () {
    expect(
      resolveAppRedirect(
        restoringSession: false,
        user: member,
        path: '/loading',
        pendingPath: 'https://example.com/steal-session',
      ),
      '/dashboard',
    );
  });
}
