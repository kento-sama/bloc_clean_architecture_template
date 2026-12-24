import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:starter_app/core/config/app_config.dart';

import '../support/app.dart';
import '../support/harness.dart';

Map<String, Object?> _signedIn({bool pin = false}) => {
  'token': 'new',
  'device_token': 'd1',
  'context': {
    ...contextJson(),
    'session': {'kind': pin ? 'pin' : 'central'},
  },
};

void main() {
  late List<(String, Object?)> sent;
  setUp(() => sent = []);

  Object? server(String method, String path, dynamic body, Uri uri) {
    if (method == 'POST') sent.add((path, body));
    final data = body is Map<String, dynamic>
        ? body
        : const <String, dynamic>{};
    return switch (path) {
      '/auth/login' when data['email'] == 'new@example.test' =>
        throw const ApiError(403, 'email_unverified'),
      '/auth/login' when data['password'] == 'right' => {
        'two_factor': {'challenge_id': 'c1', 'method': 'email'},
      },
      '/auth/login' => throw const ApiError(
        401,
        'invalid_credentials',
        'Wrong email or password.',
      ),
      '/auth/two-factor/verify' when data['code'] == '123456' => _signedIn(),
      '/auth/two-factor/verify' => throw const ApiError(
        422,
        'invalid_code',
        'Wrong code.',
      ),
      '/auth/pin-members' => [
        {'id': 'user-2', 'name': 'Ben'},
      ],
      '/auth/pin-login' when data['pin'] == '2468' => _signedIn(pin: true),
      '/auth/pin-login' => throw const ApiError(
        401,
        'invalid_pin',
        'Wrong PIN.',
      ),
      '/auth/register' ||
      '/auth/join' ||
      '/auth/email/resend' ||
      '/auth/password/forgot' ||
      '/auth/logout' => null,
      _ => throw const ConnectionLost(),
    };
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('a password and a code sign in', (tester) async {
    final app = TestApp(tester, api: server);
    await app.start();
    await tester.enterText(find.byKey(const Key('email')), 'ana@example.test');
    await tester.enterText(find.byKey(const Key('password')), 'wrong');
    final signIn = find.widgetWithText(FilledButton, 'Sign in');
    await app.tap(signIn);
    expect(find.text('Wrong email or password.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('password')), 'right');
    await app.tap(signIn);
    expect(app.path, '/code');
    expect(find.textContaining('sent to your email'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '000000');
    await app.tap(signIn);
    expect(find.text('Wrong code.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '123456');
    await app.tap(signIn);
    expect(app.path, '/home');
    expect(await app.store.read('session'), contains('"new"'));
    await app.stop();
  });

  testWidgets('an unconfirmed email can be sent again', (tester) async {
    final app = TestApp(tester, api: server);
    await app.start();
    await tester.enterText(find.byKey(const Key('email')), 'new@example.test');
    await tester.enterText(find.byKey(const Key('password')), 'right');
    await app.tap(find.widgetWithText(FilledButton, 'Sign in'));
    expect(app.path, '/verify');
    expect(find.textContaining('new@example.test'), findsOneWidget);
    await app.tap('Send the email again');
    expect(find.text('The email was sent again.'), findsOneWidget);
    expect(sent.last.$1, '/auth/email/resend');
    await app.stop();
  });

  testWidgets('somebody creates an organization', (tester) async {
    final app = TestApp(tester, api: server);
    await app.start();
    await app.tap('Create an organization');
    for (final (label, text) in [
      ('Name of the organization', 'Corner Office'),
      ('First name', 'Ana'),
      ('Last name', 'Reyes'),
      ('Email', 'ana@example.test'),
      ('Password', 'a long password'),
      ('Repeat password', 'something else'),
    ]) {
      await tester.enterText(field(label), text);
    }
    await app.tap('Create account');
    expect(find.text('The passwords differ.'), findsOneWidget);
    expect(sent, isEmpty);
    await tester.enterText(field('Repeat password'), 'a long password');
    await app.tap('Create account');
    expect(sent.single.$1, '/auth/register');
    expect(sent.single.$2, containsPair('organization_name', 'Corner Office'));
    expect(app.path, '/verify');
    await app.stop();
  });

  testWidgets('a forgotten password asks for the email', (tester) async {
    final app = TestApp(tester, api: server);
    await app.start();
    await app.tap('Forgot password');
    await tester.enterText(field('Email'), 'ana@example.test');
    await app.tap('Send reset link');
    expect(find.textContaining('is on its way'), findsOneWidget);
    await app.stop();
  });

  testWidgets('a PIN signs in on a known device', skip: !AppConfig.pinSignIn, (
    tester,
  ) async {
    final app = TestApp(tester, api: server);
    app.store.values['device_token'] = 'd1';
    await app.start();
    await app.tap('Use a PIN');
    await app.tap('Ben');
    Future<void> enter(String pin) async {
      for (final digit in pin.split('')) {
        await app.tap(find.widgetWithText(InkWell, digit));
      }
      await app.tap(find.widgetWithText(FilledButton, 'Sign in'));
    }

    await enter('1111');
    expect(find.text('Wrong PIN.'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    await enter('2468');
    expect(app.path, '/home');

    // A PIN is not enough to change the account.
    await app.open('/more/account');
    expect(find.textContaining('signed in with a PIN'), findsOneWidget);
    await app.stop();
  });
}
