import 'package:flutter_test/flutter_test.dart';
import 'package:starter_app/core/network/api_client.dart';
import 'package:starter_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:starter_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:starter_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:starter_app/features/auth/domain/entities/session_status.dart';
import 'package:starter_app/features/auth/domain/entities/sign_in_result.dart';

import '../support/harness.dart';

void main() {
  late MemorySecureStore store;
  late FakeApi api;

  /// The app after a start, on the same device.
  AuthRepositoryImpl start([ApiClient? client]) => AuthRepositoryImpl(
    AuthRemoteDataSource(client ?? api.client()),
    AuthLocalDataSource(store),
  );

  /// What the next start of the app finds.
  Future<SessionStatus> restored() async {
    final auth = start();
    await auth.restore();
    return auth.status;
  }

  setUp(() {
    store = MemorySecureStore();
    api = FakeApi((method, path, body, uri) {
      final data = body as Map<String, dynamic>? ?? const {};
      return switch (path) {
        '/auth/login' when data['password'] == 'code' => {
          'two_factor': {'challenge_id': 'c1', 'method': 'email'},
        },
        '/auth/login' when data['password'] == 'right' => {
          'token': 't1',
          'device_token': 'd1',
          'context': contextJson(),
        },
        '/auth/login' when data['password'] == 'unverified' =>
          throw const ApiError(403, 'email_unverified'),
        '/auth/login' => throw const ApiError(
          401,
          'invalid_credentials',
          'Wrong email or password.',
        ),
        '/auth/two-factor/verify' => {'token': 't2', 'context': contextJson()},
        '/auth/pin-members' => [
          {'id': 'user-2', 'name': 'Ben'},
        ],
        '/auth/logout' => throw const ConnectionLost(),
        _ => throw ApiError(404, 'not_found', path),
      };
    });
  });

  test('a session is restored without a connection', () async {
    final result = await start().signIn('ana@example.test', 'right');
    expect(result, const SignedIn());

    api.respond = (_, _, _, _) => throw const ConnectionLost();
    final client = api.client();
    final auth = start(client);
    expect(auth.status, const SessionUnknown());
    await auth.restore();
    expect(auth.status.session!.user.name, 'Ana');
    expect(client.token, 't1');
  });

  test('a stored session that cannot be read is forgotten', () async {
    store.values['session'] = '{"token": 1}';
    expect(await restored(), const SessionNone());
    expect(store.values, isNot(contains('session')));
  });

  test('wrong credentials store nothing', () async {
    final auth = start();
    await auth.restore();
    await expectLater(
      auth.signIn('ana@example.test', 'wrong'),
      failsWith('invalid_credentials'),
    );
    // Without a reason, because no session has ended.
    expect(auth.status, const SessionNone());
    expect(await restored(), const SessionNone());
  });

  test('a two-factor sign-in needs the code', () async {
    final auth = start();
    final result = await auth.signIn('ana@example.test', 'code');
    expect(result, const CodeRequired(challengeId: 'c1', method: 'email'));
    expect(await restored(), const SessionNone());
    expect(await auth.verifyCode('c1', '123456'), const SignedIn());
    expect(auth.status.session!.token, 't2');
  });

  test('an unconfirmed email is a step, not an error', () async {
    expect(
      await start().signIn('ana@example.test', 'unverified'),
      const EmailUnverified('ana@example.test'),
    );
  });

  test(
    'an account that is about to be deleted signs in only to stay',
    () async {
      api.respond = (method, path, body, uri) => switch (path) {
        '/auth/login' => {
          'deletion': {
            'ticket': 'tkt_1',
            'due_at': '2027-01-22T08:00:00Z',
            'deletes_organization': true,
          },
        },
        '/auth/keep-account' when (body as Map)['ticket'] == 'tkt_1' => {
          'token': 't3',
          'device_token': 'd1',
          'context': contextJson(),
        },
        _ => throw ApiError(404, 'not_found', path),
      };
      final auth = start();
      final result = await auth.signIn('ana@example.test', 'right');
      expect((result as AccountLeaving).deletesOrganization, isTrue);
      expect(await restored(), const SessionNone());
      expect(await auth.keepAccount(result.ticket), const SignedIn());
      expect((await restored()).session!.token, 't3');
    },
  );

  test('PIN sign-in needs a known device', () async {
    final auth = start();
    expect(await auth.pinPeople(), isEmpty);
    expect(api.requests, isEmpty);
    await auth.signIn('ana@example.test', 'right');
    expect((await auth.pinPeople()).single.name, 'Ben');
  });

  test('signing out works offline and keeps the device known', () async {
    final auth = start();
    await auth.signIn('ana@example.test', 'right');
    await auth.signOut();
    expect(auth.status, const SessionNone());
    expect(await restored(), const SessionNone());
    expect(await auth.pinPeople(), hasLength(1));
  });

  test('changed rights are announced and stored, equal ones are not', () async {
    final auth = start();
    await auth.signIn('ana@example.test', 'right');
    final changes = <SessionStatus>[];
    auth.statusChanges.listen(changes.add);

    api.respond = (_, _, _, _) => contextJson();
    await auth.refresh();
    await pumpEventQueue();
    expect(changes, isEmpty);

    api.respond = (_, _, _, _) => contextJson(permissions: memberPermissions);
    await auth.refresh();
    await pumpEventQueue();
    expect(changes.single.access.permissions, memberPermissions.toSet());
    expect((await restored()).access, changes.single.access);
  });

  test('a sign-out during a refresh wins', () async {
    final auth = start();
    await auth.signIn('ana@example.test', 'right');
    api.respond = (_, _, _, _) => contextJson(organization: 'New Office');
    final refresh = auth.refresh();
    await auth.endSession(const EndedByServer());
    await refresh;
    expect(auth.status, const SessionNone(EndedByServer()));
    expect(await restored(), const SessionNone());
  });

  test('the app reacts when the server ends its session', () async {
    final client = api.client();
    final auth = start(client);
    await auth.signIn('ana@example.test', 'right');
    api.respond = (_, _, _, _) => throw const ApiError(401, 'unauthenticated');
    await expectLater(client.get('/notes'), failsWith('unauthenticated'));
    expect(auth.status, const SessionNone(EndedByServer()));
    expect(client.token, isNull);
  });
}
