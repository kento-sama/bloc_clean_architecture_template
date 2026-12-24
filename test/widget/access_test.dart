import 'package:flutter_test/flutter_test.dart';
import 'package:starter_app/app/route_access.dart';
import 'package:starter_app/core/access/access_control.dart';

import '../support/app.dart';
import '../support/harness.dart';

/// Screens that the role "member" may not open. Add yours.
const _restricted = ['/more/members', '/more/roles'];

const _open = [
  '/home',
  '/notes',
  '/more',
  '/more/organization',
  '/more/account',
];

/// Answers `GET /me` with [context]. Everything else is offline.
Responder _me(Map<String, dynamic> Function() context) =>
    (method, path, body, uri) =>
        path == '/me' ? context() : throw const ConnectionLost();

void main() {
  test('route rules follow the permissions', () {
    final member = memberSession().access;
    for (final path in _open) {
      expect(canOpen(path, member), isTrue, reason: path);
    }
    for (final path in _restricted) {
      expect(canOpen(path, member), isFalse, reason: path);
      expect(canOpen(path, ownerSession().access), isTrue, reason: path);
      expect(canOpen(path, superAdminSession().access), isTrue, reason: path);
    }
    // A path without a rule is closed for everybody.
    expect(canOpen('/unknown', superAdminSession().access), isFalse);
    // The first screen must be open to everybody.
    expect(canOpen(homePath, AccessControl.none), isTrue);
  });

  testWidgets('a member sees no closed screens and cannot open them by link', (
    tester,
  ) async {
    final app = TestApp(tester);
    await app.start(session: memberSession());
    for (final path in _restricted) {
      await app.open(path);
      expect(app.path, homePath, reason: path);
    }
    await app.tap('More');
    expect(find.text('My account'), findsOneWidget);
    for (final label in ['Members', 'Roles and permissions']) {
      expect(find.text(label), findsNothing);
    }
    await app.tap('Organization');
    expect(find.text('Save'), findsNothing);
    await app.stop();
  });

  testWidgets('a superadmin without any permission sees everything', (
    tester,
  ) async {
    final app = TestApp(tester);
    await app.start(session: superAdminSession());
    expect(find.text('Notes'), findsOneWidget);
    await app.tap('More');
    for (final label in ['Members', 'Roles and permissions', 'My account']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await app.stop();
  });

  testWidgets('permissions that are taken away close the open screen', (
    tester,
  ) async {
    var permissions = ownerPermissions;
    final app = TestApp(
      tester,
      api: _me(() => contextJson(permissions: permissions)),
    );
    await app.start(session: ownerSession());
    await app.open('/more/members');
    expect(app.path, '/more/members');

    permissions = const [];
    await tester.pump(const Duration(minutes: 1));
    await app.settle();
    expect(app.path, homePath);
    expect(find.text('Notes'), findsNothing);
    expect(await app.store.read('session'), isNot(contains('members.view')));
    await app.stop();
  });

  testWidgets('a removed member is signed out', (tester) async {
    final app = TestApp(
      tester,
      api: (method, path, body, uri) =>
          throw const ApiError(401, 'unauthenticated'),
    );
    await app.start(session: memberSession());
    expect(find.textContaining('Your session has ended'), findsOneWidget);
    expect(await app.store.read('session'), isNull);
    await app.stop();
  });

  testWidgets('an app that is too old asks for an update', (tester) async {
    final app = TestApp(
      tester,
      api: (method, path, body, uri) =>
          throw const ApiError(426, 'app_outdated'),
    );
    app.api.updateRequired = true;
    await app.start(session: memberSession());
    expect(find.textContaining('Please update the app'), findsOneWidget);
    await app.stop();
  });
}
