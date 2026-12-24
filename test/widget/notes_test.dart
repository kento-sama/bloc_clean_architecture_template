import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app.dart';
import '../support/harness.dart';

/// Tests of the example feature. Copy them together with the feature.
void main() {
  late List<Map<String, dynamic>> notes;
  setUp(
    () => notes = [
      {
        'id': 'note-1',
        'title': 'Call the supplier',
        'body': 'Before noon',
        'user_id': 'user-2',
        'author': 'Ben',
        'created_at': '2026-12-22T01:00:00Z',
      },
    ],
  );

  Object? server(String method, String path, dynamic body, Uri uri) {
    final data = body is Map<String, dynamic>
        ? body
        : const <String, dynamic>{};
    switch ((method, path)) {
      case ('GET', '/notes'):
        return notes;
      case ('POST', '/notes'):
        if (data['title'] == 'Refused') {
          throw const ApiError(422, 'validation_failed', 'Not this title.');
        }
        notes = [
          {...notes.first, 'id': 'note-2', ...data},
          ...notes,
        ];
        return notes.first;
      case ('PATCH', '/notes/note-1'):
        notes = [
          {...notes.single, ...data},
        ];
        return notes.single;
      case ('DELETE', '/notes/note-1'):
        notes = [];
        return null;
      case _:
        throw const ConnectionLost();
    }
  }

  testWidgets('a note is added, changed and deleted', (tester) async {
    final app = TestApp(tester, api: server);
    await app.start(session: memberSession());
    await app.tap('Notes');
    expect(find.text('My notes'), findsOneWidget);
    expect(find.textContaining('Ben ·'), findsNothing);

    await app.tap('Add note');
    await app.tap('Save');
    expect(find.text('This is required.'), findsOneWidget);
    final title = find.byKey(const Key('note-title'));
    await tester.enterText(title, 'Refused');
    await app.tap('Save');
    expect(find.text('Not this title.'), findsOneWidget);
    await tester.enterText(title, 'Second note');
    await app.tap('Save');
    expect(find.text('Second note'), findsOneWidget);

    notes = [notes.last];
    await app.tap('Call the supplier');
    await tester.enterText(title, 'Call them again');
    await app.tap('Save');
    expect(find.text('Call them again'), findsOneWidget);

    await app.tap('Call them again');
    await app.tap('Delete note');
    await app.tap(find.widgetWithText(FilledButton, 'Delete'));
    expect(find.text('There are no notes yet.'), findsOneWidget);
    await app.stop();
  });

  testWidgets('somebody who manages notes sees who wrote them', (tester) async {
    final app = TestApp(tester, api: server);
    await app.start(session: ownerSession());
    await app.tap('Notes');
    expect(find.text('My notes'), findsNothing);
    expect(find.textContaining('Ben ·'), findsOneWidget);
    await app.stop();
  });

  testWidgets('other rights load the list again', (tester) async {
    var permissions = memberPermissions;
    final app = TestApp(
      tester,
      api: (method, path, body, uri) => path == '/me'
          ? contextJson(permissions: permissions)
          : server(method, path, body, uri),
    );
    await app.start(session: ownerSession());
    await app.tap('Notes');
    expect(find.text('My notes'), findsOneWidget);
    int loads() =>
        app.api.requests.where((request) => request == 'GET /notes').length;
    expect(loads(), 1);

    permissions = ownerPermissions;
    await tester.pump(const Duration(minutes: 1));
    await app.settle();
    expect(find.text('My notes'), findsNothing);
    expect(loads(), 2);
    await app.stop();
  });

  testWidgets('a removed person leaves an open form', (tester) async {
    final app = TestApp(tester, api: server);
    await app.start(session: memberSession());
    await app.tap('Notes');
    await app.tap('Call the supplier');
    app.api.respond = (_, _, _, _) =>
        throw const ApiError(401, 'unauthenticated');
    await app.tap('Save');
    expect(app.path, '/login');
    expect(tester.takeException(), isNull);
    await app.stop();
  });

  testWidgets('a failed load can be tried again', (tester) async {
    final app = TestApp(tester);
    await app.start(session: memberSession());
    await app.tap('Notes');
    expect(find.textContaining('No connection'), findsOneWidget);
    app.api.respond = server;
    await app.tap('Try again');
    expect(find.text('Call the supplier'), findsOneWidget);
    await app.stop();
  });

  testWidgets('a failed refresh keeps the list and says why', (tester) async {
    final app = TestApp(tester, api: server);
    await app.start(session: memberSession());
    await app.tap('Notes');
    app.api.respond = (_, _, _, _) => throw const ConnectionLost();
    await tester.fling(
      find.text('Call the supplier'),
      const Offset(0, 400),
      1000,
    );
    await app.settle();
    expect(find.text('Call the supplier'), findsOneWidget);
    expect(find.textContaining('No connection'), findsOneWidget);

    app.api.respond = server;
    notes = [];
    await tester.fling(
      find.text('Call the supplier'),
      const Offset(0, 400),
      1000,
    );
    await app.settle();
    expect(find.text('There are no notes yet.'), findsOneWidget);
    await app.stop();
  });
}
