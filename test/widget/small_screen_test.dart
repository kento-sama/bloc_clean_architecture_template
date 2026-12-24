import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_app/core/config/app_config.dart';

import '../support/app.dart';
import '../support/harness.dart';

Object? _server(String method, String path, _, Uri uri) => switch (path) {
  '/members' => [
    {
      'id': 'user-2',
      'name': 'Ben with quite a long name for a small screen',
      'email': 'ben@example.test',
      'status': 'inactive',
      'has_pin': true,
      'has_account': false,
      'roles': [
        {'id': 'r1', 'name': 'member'},
      ],
      'permissions': <String>[],
    },
  ],
  '/notes' => [
    {
      'id': 'n1',
      'title': 'A note with a title that needs more than one line to fit',
      'body': null,
      'user_id': 'user-2',
      'author': 'Ben with quite a long name for a small screen',
      'created_at': '2026-12-22T01:00:00Z',
    },
  ],
  '/roles' => [
    {
      'id': 'r1',
      'name': 'member',
      'is_system': true,
      'permissions': ['notes.write'],
    },
  ],
  '/permissions' => [
    {'name': 'notes.write', 'label': 'Write notes', 'group': 'Notes'},
    {'name': 'notes.manage', 'label': 'Manage notes', 'group': 'Notes'},
  ],
  '/auth/security' => {'email': 'ana@example.test', 'two_factor_method': null},
  '/auth/sessions' => [
    {
      'id': 's1',
      'current': false,
      'user_agent': 'Dart/3.14 (dart:io) on a phone with a long description',
      'ip_address': '203.0.113.7',
      'last_active_at': '2026-12-22T01:00:00Z',
    },
  ],
  '/auth/deletion' => {'deletes_organization': true, 'days': 30},
  _ => throw const ConnectionLost(),
};

void main() {
  const sizes = {
    'a small phone': Size(360, 640),
    'a phone on its side': Size(740, 360),
    'a small tablet': Size(600, 960),
    'a tablet': Size(800, 1280),
    'a tablet on its side': Size(1280, 800),
  };

  // A layout that does not fit throws, which fails the test.
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('every signed-in screen fits $device with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = TestApp(tester, api: _server);
      await app.start(session: ownerSession(), size: size);
      for (final path in [
        '/home',
        '/notes',
        '/more',
        '/more/members',
        '/more/roles',
        '/more/organization',
        '/more/account',
      ]) {
        await app.open(path);
        expect(app.path, path);
        expect(tester.takeException(), isNull, reason: path);
      }

      await app.open('/more/account');
      await tester.scrollUntilVisible(
        find.text('Delete my account'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await app.tap('Delete my account');
      expect(tester.takeException(), isNull, reason: 'delete account');

      await app.open('/notes');
      await app.tap(find.textContaining('A note with'));
      expect(tester.takeException(), isNull, reason: 'note');

      await app.open('/more/members');
      await app.tap(find.textContaining('Ben with'));
      await app.tap('Extra permissions');
      expect(find.text('Manage notes'), findsOneWidget);
      await app.stop();
    });

    testWidgets('every sign-in screen fits $device with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = TestApp(tester);
      await app.start(size: size);
      for (final path in [
        '/login',
        '/register',
        '/join',
        '/verify',
        '/code',
        '/forgot',
        if (AppConfig.pinSignIn) '/pin',
      ]) {
        await app.open(path);
        expect(app.path, path);
        expect(tester.takeException(), isNull, reason: path);
      }
      // A person who is signed out cannot open anything else.
      await app.open('/notes');
      expect(app.path, '/login');
      await app.stop();
    });
  }
}
