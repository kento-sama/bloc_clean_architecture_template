import 'package:flutter_test/flutter_test.dart';
import 'package:starter_app/core/access/access_control.dart';
import 'package:starter_app/core/access/permissions.dart';

import '../support/harness.dart';

void main() {
  test('a person has only the permissions that were granted', () {
    final access = memberSession().access;
    expect(access.can(Permissions.notesWrite), isTrue);
    expect(access.can(Permissions.membersManage), isFalse);
    expect(
      access.allows(
        const AccessRule([Permissions.notesWrite, Permissions.notesManage]),
      ),
      isFalse,
    );
  });

  test('a superadmin may do everything, also what is added later', () {
    final access = superAdminSession().access;
    expect(access.permissions, isEmpty);
    for (final permission in [...ownerPermissions, 'something.new']) {
      expect(access.can(permission), isTrue, reason: permission);
    }
  });

  test('nobody signed in means no rights', () {
    expect(AccessControl.none.can(Permissions.notesWrite), isFalse);
  });
}
