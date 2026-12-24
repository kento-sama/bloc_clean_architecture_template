import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:starter_app/core/config/app_config.dart';

import '../support/app.dart';
import '../support/harness.dart';

/// A server that remembers what the person changed.
class _Server {
  String? twoFactor;
  String password = 'right';
  String? pin;
  var sessions = ['this', 'phone', 'laptop'];

  Object? answer(String method, String path, dynamic body, Uri uri) {
    final data = body is Map<String, dynamic>
        ? body
        : const <String, dynamic>{};
    void checkPassword(Object? given) {
      if (given != password) {
        throw const ApiError(422, 'validation_failed', 'Wrong password.');
      }
    }

    switch ((method, path)) {
      case ('GET', '/auth/security'):
        return {'email': 'ana@example.test', 'two_factor_method': twoFactor};
      case ('POST', '/auth/two-factor'):
        checkPassword(data['password']);
        if (data['method'] == 'authenticator') {
          return {'confirmation_required': true, 'secret': 'SECRET123'};
        }
        twoFactor = 'email';
        return {'confirmation_required': false};
      case ('POST', '/auth/two-factor/confirm'):
        if (data['code'] != '123456') {
          throw const ApiError(422, 'invalid_code', 'Wrong code.');
        }
        twoFactor = 'authenticator';
        return {
          'recovery_codes': ['code-a', 'code-b'],
        };
      case ('DELETE', '/auth/two-factor'):
        checkPassword(data['password']);
        twoFactor = null;
        return null;
      case ('POST', '/auth/password/change'):
        checkPassword(data['current_password']);
        password = data['password'] as String;
        return null;
      case ('PUT', '/me/pin'):
        pin = data['pin'] as String;
        return null;
      case ('GET', '/auth/sessions'):
        return [
          for (final id in sessions)
            {
              'id': id,
              'current': id == 'this',
              'user_agent': 'The $id',
              'ip_address': null,
              'last_active_at': null,
            },
        ];
      case ('DELETE', '/auth/sessions/phone'):
        sessions.remove('phone');
        return null;
      case ('DELETE', '/auth/sessions'):
        sessions = ['this'];
        return null;
      case _:
        throw const ConnectionLost();
    }
  }
}

void main() {
  late _Server server;
  late TestApp app;

  Future<void> open(WidgetTester tester) async {
    server = _Server();
    app = TestApp(tester, api: server.answer);
    await app.start(session: ownerSession());
    await app.open('/more/account');
  }

  /// Fills in the dialog that asks for one thing.
  Future<void> answer(WidgetTester tester, String text, String button) async {
    await tester.enterText(find.byType(TextField), text);
    await app.tap(button);
  }

  testWidgets('codes by email are turned on and off', (tester) async {
    await open(tester);
    expect(find.text('Off'), findsOneWidget);

    await app.tap('Two-factor sign-in');
    await app.tap('Email');
    await answer(tester, 'wrong', 'Continue');
    expect(find.text('Wrong password.'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);

    await app.tap('Two-factor sign-in');
    await app.tap('Email');
    await answer(tester, 'right', 'Continue');
    expect(find.text('On, with codes by email'), findsOneWidget);

    await app.tap('Two-factor sign-in');
    await answer(tester, 'right', 'Turn off');
    expect(find.text('Off'), findsOneWidget);
    await app.stop();
  });

  testWidgets('an authenticator app needs a code and gives recovery codes', (
    tester,
  ) async {
    await open(tester);
    await app.tap('Two-factor sign-in');
    await app.tap('Authenticator app');
    await answer(tester, 'right', 'Continue');
    expect(find.text('SECRET123'), findsOneWidget);
    await answer(tester, '000000', 'Confirm');
    expect(find.text('Wrong code.'), findsOneWidget);
    expect(find.text('SECRET123'), findsOneWidget);
    await answer(tester, '123456', 'Confirm');
    expect(find.text('code-a\ncode-b'), findsOneWidget);
    await app.tap('I saved them');
    expect(find.text('On, with an authenticator app'), findsOneWidget);
    await app.stop();
  });

  testWidgets('other devices are signed out', (tester) async {
    await open(tester);
    expect(find.text('This device'), findsOneWidget);
    expect(find.text('The laptop'), findsOneWidget);
    await app.tap(find.byTooltip('Sign out this device'));
    expect(find.text('The phone'), findsNothing);
    expect(find.text('The laptop'), findsOneWidget);
    await app.tap('Sign out others');
    expect(find.text('The laptop'), findsNothing);
    expect(find.text('This device'), findsOneWidget);
    await app.stop();
  });

  testWidgets('the password is changed', (tester) async {
    await open(tester);
    await app.tap('Change password');
    final button = find.widgetWithText(FilledButton, 'Change password');
    Future<void> fillIn(String current, String repeated) async {
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), current);
      await tester.enterText(fields.at(1), 'a new password');
      await tester.enterText(fields.at(2), repeated);
      await app.tap(button);
    }

    await fillIn('right', 'another password');
    expect(find.text('The passwords differ.'), findsOneWidget);
    await fillIn('wrong', 'a new password');
    expect(find.text('Wrong password.'), findsOneWidget);
    await fillIn('right', 'a new password');
    expect(find.text('Your password was changed.'), findsOneWidget);
    expect(server.password, 'a new password');
    expect(find.text('My account'), findsOneWidget);
    await app.stop();
  });

  testWidgets('a PIN has at least 4 digits', skip: !AppConfig.pinSignIn, (
    tester,
  ) async {
    await open(tester);
    await app.tap('Set my PIN');
    await answer(tester, '12', 'Save');
    expect(find.text('A PIN has 4 to 6 digits.'), findsOneWidget);
    expect(server.pin, isNull);
    await app.tap('Set my PIN');
    await answer(tester, '1234', 'Save');
    expect(find.text('Your PIN was saved.'), findsOneWidget);
    expect(server.pin, '1234');
    await app.stop();
  });
}
