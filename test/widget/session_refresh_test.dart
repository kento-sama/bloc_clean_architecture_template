import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:starter_app/core/di.dart';
import 'package:starter_app/features/auth/presentation/bloc/session_bloc.dart';

import '../support/app.dart';
import '../support/harness.dart';

void main() {
  int refreshes(TestApp app) =>
      app.api.requests.where((request) => request == 'GET /me').length;

  testWidgets('new names and rights arrive without signing in again', (
    tester,
  ) async {
    final app = TestApp(
      tester,
      api: (method, path, body, uri) => path == '/me'
          ? contextJson(organization: 'New Office')
          : throw const ConnectionLost(),
    );
    await app.start(session: ownerSession());
    expect(refreshes(app), 1);
    expect(find.text('New Office'), findsOneWidget);
    expect(await app.store.read('session'), contains('New Office'));
    await app.stop();
  });

  testWidgets('an unchanged answer changes nothing', (tester) async {
    final app = TestApp(
      tester,
      api: (method, path, body, uri) =>
          path == '/me' ? contextJson() : throw const ConnectionLost(),
    );
    await app.start(session: ownerSession());
    var changes = 0;
    di<SessionBloc>().stream.listen((_) => changes++);
    await tester.pump(const Duration(minutes: 1));
    await app.settle();
    expect(refreshes(app), 2);
    expect(changes, 0);
    await app.stop();
  });

  testWidgets('without a connection the person stays signed in', (
    tester,
  ) async {
    final app = TestApp(tester);
    await app.start(session: ownerSession());
    await tester.pump(const Duration(minutes: 1));
    await app.settle();
    expect(refreshes(app), 2);
    expect(find.text('Corner Office'), findsOneWidget);
    await app.stop();
  });

  testWidgets('a hidden app waits, and asks as soon as it is back', (
    tester,
  ) async {
    final app = TestApp(tester);
    await app.start(session: ownerSession());
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(minutes: 3));
    expect(refreshes(app), 1);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await app.settle();
    expect(refreshes(app), 2);
    await app.stop();
  });

  testWidgets('it stops after the sign-out', (tester) async {
    final app = TestApp(tester);
    await app.start(session: ownerSession());
    await app.tap('More');
    await app.tap('Sign out');
    await app.tap(find.widgetWithText(FilledButton, 'Sign out'));
    expect(find.text('Forgot password'), findsOneWidget);
    final before = refreshes(app);
    await tester.pump(const Duration(minutes: 5));
    expect(refreshes(app), before);
    await app.stop();
  });
}
