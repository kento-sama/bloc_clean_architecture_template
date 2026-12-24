import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:starter_app/features/auth/data/models/session_model.dart';

import '../support/app.dart';
import '../support/harness.dart';

/// A server on which one person can delete their account.
class _Server {
  _Server({this.deletesOrganization = true});

  bool deletesOrganization;

  /// What the app was told to delete. Null until somebody asks for it.
  Map<String, dynamic>? request;

  Object? answer(String method, String path, dynamic body, Uri uri) {
    switch ((method, path)) {
      case ('GET', '/auth/security'):
        return {'email': 'ana@example.test', 'two_factor_method': null};
      case ('GET', '/auth/sessions'):
        return <Object>[];
      case ('GET', '/auth/deletion'):
        return {'deletes_organization': deletesOrganization, 'days': 30};
      case ('POST', '/auth/deletion'):
        final data = body as Map<String, dynamic>;
        if (data['password'] != 'right') {
          throw const ApiError(422, 'validation_failed', 'Wrong password.');
        }
        if (data['deletes_organization'] != deletesOrganization) {
          throw const ApiError(409, 'deletion_changed', 'The owners changed.');
        }
        request = data;
        return {'due_at': '2027-01-22T08:00:00Z'};
      case ('POST', '/auth/login'):
        return {
          'deletion': {
            'ticket': 'tkt_1',
            'due_at': '2027-01-22T08:00:00Z',
            'deletes_organization': deletesOrganization,
          },
        };
      case ('POST', '/auth/keep-account'):
        return {'token': 'new', 'device_token': 'd1', 'context': contextJson()};
      case _:
        throw const ConnectionLost();
    }
  }
}

void main() {
  late TestApp app;

  Future<void> open(
    WidgetTester tester,
    _Server server, {
    SessionModel? session,
  }) async {
    app = TestApp(tester, api: server.answer);
    await app.start(session: session ?? ownerSession());
    await app.open('/more/account');
    await app.tap('Delete my account');
  }

  final submit = find.widgetWithText(FilledButton, 'Delete my account');

  Future<void> fillIn(WidgetTester tester, {String password = 'right'}) async {
    await tester.enterText(find.byType(TextFormField), password);
    if (!tester.widget<Checkbox>(find.byType(Checkbox)).value!) {
      await app.tap(find.byType(CheckboxListTile));
    }
  }

  testWidgets('the only owner deletes the organization and can come back', (
    tester,
  ) async {
    final server = _Server();
    await open(tester, server);
    expect(find.textContaining('whole organization is'), findsOneWidget);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    await fillIn(tester, password: 'wrong');
    await app.tap(submit);
    expect(find.text('Wrong password.'), findsOneWidget);
    expect(server.request, isNull);

    await fillIn(tester);
    await app.tap(submit);
    expect(server.request!['deletes_organization'], isTrue);
    expect(
      find.textContaining('your organization will be deleted on'),
      findsOneWidget,
    );

    // "Not now" leaves the person on the sign-in screen.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'ana@example.test');
    await tester.enterText(fields.last, 'right');
    await app.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await app.tap('Not now');
    expect(app.api.requests, isNot(contains('POST /auth/keep-account')));

    await app.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await app.tap('Keep my account');
    expect(app.api.requests, contains('POST /auth/keep-account'));
    expect(find.text('Keep your account?'), findsNothing);
    expect(app.path, '/home');
    await app.stop();
  });

  testWidgets('somebody else leaves and the organization stays', (
    tester,
  ) async {
    final server = _Server(deletesOrganization: false);
    await open(tester, server, session: memberSession());
    expect(find.textContaining('organization stays'), findsOneWidget);
    await fillIn(tester);
    await app.tap(submit);
    expect(server.request!['deletes_organization'], isFalse);
    expect(find.textContaining('Your account will be deleted'), findsOneWidget);
    await app.stop();
  });

  testWidgets('new owners change the warning before anything is deleted', (
    tester,
  ) async {
    final server = _Server();
    await open(tester, server);
    await fillIn(tester);
    server.deletesOrganization = false;
    await app.tap(submit);
    expect(server.request, isNull);
    expect(find.textContaining('organization stays'), findsOneWidget);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await app.stop();
  });
}
