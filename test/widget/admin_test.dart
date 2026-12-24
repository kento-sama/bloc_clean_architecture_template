import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app.dart';
import '../support/harness.dart';

/// A server with members, roles and an organization that can be changed.
class _Server {
  _Server({this.permissions = ownerPermissions});

  List<String> permissions;
  String organization = 'Corner Office';
  final changes = <String>[];
  Object? lastBody;
  var members = [
    _member('user-1', 'Ana', 'owner'),
    _member('user-2', 'Ben', 'member'),
  ];
  var roles = [
    _role('owner', isSystem: true, permissions: ownerPermissions),
    _role('member', isSystem: true, permissions: memberPermissions),
    _role('helper', permissions: ['notes.write']),
  ];

  static Map<String, Object?> _member(String id, String name, String role) => {
    'id': id,
    'name': name,
    'email': '$id@example.test',
    'status': 'active',
    'has_pin': true,
    'has_account': true,
    'roles': [
      {'id': role, 'name': role},
    ],
    'permissions': <String>[],
  };

  static Map<String, Object?> _role(
    String name, {
    bool isSystem = false,
    required List<String> permissions,
  }) => {
    'id': name,
    'name': name,
    'is_system': isSystem,
    'permissions': permissions,
  };

  Object? answer(String method, String path, dynamic body, Uri uri) {
    if (method != 'GET') {
      changes.add('$method $path');
      lastBody = body;
    }
    final data = body is Map<String, dynamic>
        ? body
        : const <String, dynamic>{};
    switch ((method, path)) {
      case ('GET', '/me'):
        return contextJson(
          organization: organization,
          permissions: permissions,
        );
      case ('PATCH', '/organization'):
        organization = data['name'] as String;
        return null;
      case ('GET', '/members'):
        return members;
      case ('POST', '/members'):
        members = [...members, _member('user-3', data['name'] as String, 'x')];
        return null;
      case ('PATCH', '/members/user-2'):
        members[1] = {...members[1], 'name': data['name']};
        return null;
      case ('DELETE', '/members/user-2'):
        members.removeAt(1);
        return null;
      case ('GET', '/roles'):
        return roles;
      case ('PATCH', '/roles/helper'):
        roles[2] = {...roles[2], ...data};
        return null;
      case ('DELETE', '/roles/helper'):
        throw const ApiError(409, 'role_in_use', 'Somebody has this role.');
      case ('GET', '/permissions'):
        return [
          {'name': 'notes.write', 'label': 'Write notes', 'group': 'Notes'},
          {'name': 'notes.manage', 'label': 'Manage notes', 'group': 'Notes'},
        ];
      case _:
        throw const ConnectionLost();
    }
  }
}

void main() {
  late TestApp app;
  Future<void> open(WidgetTester tester, _Server server, String path) async {
    app = TestApp(tester, api: server.answer);
    await app.start(session: ownerSession());
    await app.open(path);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('a member is added, changed and removed', (tester) async {
    final server = _Server();
    await open(tester, server, '/more/members');

    await app.tap('Add member');
    await tester.enterText(field('Name'), 'Cleo');
    await tester.enterText(
      find.byType(TextFormField).last,
      'cleo@example.test',
    );
    await app.tap('Save');
    expect(find.text('Choose a role.'), findsOneWidget);
    expect(server.changes, isEmpty);
    await app.tap(find.byType(DropdownButtonFormField<String>));
    await app.tap(find.text('helper').last);
    await app.tap('Save');
    expect(server.changes.single, 'POST /members');
    expect(server.lastBody, {
      'name': 'Cleo',
      'role_id': 'helper',
      'email': 'cleo@example.test',
    });
    expect(find.text('Cleo'), findsOneWidget);

    // Only what changed is sent.
    await app.tap('Ben');
    await tester.enterText(field('Name'), 'Benjamin');
    await app.tap('Save');
    expect(server.changes.last, 'PATCH /members/user-2');
    expect(server.lastBody, {'name': 'Benjamin'});
    expect(find.text('Benjamin'), findsOneWidget);

    await app.tap('Benjamin');
    await app.tap('Remove from the organization');
    await app.tap(find.widgetWithText(FilledButton, 'Remove'));
    expect(find.text('Benjamin'), findsNothing);
    expect(find.text('Cleo'), findsOneWidget);
    await app.stop();
  });

  testWidgets('nobody can change their own role or remove themselves', (
    tester,
  ) async {
    await open(tester, _Server(), '/more/members');
    await app.tap('Ana');
    expect(find.text('You cannot change your own role'), findsOneWidget);
    expect(find.text('Remove from the organization'), findsNothing);
    expect(find.text('Can sign in'), findsNothing);
    await app.stop();
  });

  testWidgets('somebody who may not see roles can still edit the rest', (
    tester,
  ) async {
    final server = _Server(permissions: ['members.view', 'members.manage']);
    await open(tester, server, '/more/members');
    await app.tap('Ben');
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    expect(app.api.requests, isNot(contains('GET /roles')));
    await tester.enterText(field('Name'), 'Benjamin');
    await app.tap('Save');
    expect(find.text('Benjamin'), findsOneWidget);

    await app.tap('Add member');
    await tester.enterText(field('Name'), 'Cleo');
    await tester.enterText(
      find.byType(TextFormField).last,
      'cleo@example.test',
    );
    await app.tap('Save');
    expect(find.textContaining('must choose one'), findsOneWidget);
    await app.stop();
  });

  testWidgets('a role is changed, and one in use cannot be deleted', (
    tester,
  ) async {
    final server = _Server();
    await open(tester, server, '/more/roles');
    await app.tap('owner');
    expect(find.text('This role cannot be changed here.'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    await app.tap(find.byType(BackButton));

    await app.tap('helper');
    await app.tap('Manage notes');
    await app.tap('Save');
    expect(server.changes.single, 'PATCH /roles/helper');
    expect(server.lastBody, {
      'name': 'helper',
      'permissions': ['notes.write', 'notes.manage'],
    });
    await app.tap('helper');
    await app.tap('Delete role');
    await app.tap(find.widgetWithText(FilledButton, 'Delete'));
    expect(find.text('Somebody has this role.'), findsOneWidget);
    await app.stop();
  });

  testWidgets('a new name of the organization shows at once', (tester) async {
    await open(tester, _Server(), '/more/organization');
    await tester.enterText(field('Name'), 'New Office');
    await app.tap('Save');
    expect(app.path, '/more');
    expect(find.text('New Office'), findsOneWidget);
    await app.stop();
  });
}
