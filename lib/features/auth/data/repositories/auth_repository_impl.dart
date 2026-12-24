import 'dart:async';

import '../../../../core/error/app_failure.dart';
import '../../domain/entities/new_account.dart';
import '../../domain/entities/pin_person.dart';
import '../../domain/entities/session_status.dart';
import '../../domain/entities/sign_in_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/session_model.dart';
import '../models/sign_in_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._local) {
    _remote.onSessionEnded(() => unawaited(endSession(const EndedByServer())));
  }

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final _changes = StreamController<SessionStatus>.broadcast();

  SessionStatus _status = const SessionUnknown();

  @override
  SessionStatus get status => _status;

  @override
  Stream<SessionStatus> get statusChanges => _changes.stream;

  void _setStatus(SessionStatus status) {
    _status = status;
    if (!_changes.isClosed) _changes.add(status);
  }

  @override
  Future<void> createOrganization(
    NewAccount account, {
    required String organizationName,
  }) => _remote.createOrganization(account, organizationName);

  @override
  Future<void> joinOrganization(NewAccount account) =>
      _remote.joinOrganization(account);

  @override
  Future<SignInResult> signIn(String email, String password) async {
    try {
      return await _accept(
        await _remote.signIn(
          email: email,
          password: password,
          installationId: await _local.installationId(),
        ),
      );
    } on AppFailure catch (failure) {
      if (failure.code == 'email_unverified') return EmailUnverified(email);
      rethrow;
    }
  }

  @override
  Future<SignInResult> verifyCode(String challengeId, String code) async =>
      _accept(await _remote.verifyCode(challengeId, code));

  @override
  Future<SignInResult> keepAccount(String ticket) async =>
      _accept(await _remote.keepAccount(ticket));

  @override
  Future<List<PinPerson>> pinPeople() async {
    final deviceToken = await _local.deviceToken();
    if (deviceToken == null) return const [];
    try {
      return await _remote.pinPeople(deviceToken);
    } on AppFailure catch (failure) {
      if (failure.code == 'device_not_registered') return const [];
      rethrow;
    }
  }

  @override
  Future<SignInResult> signInWithPin(String userId, String pin) async =>
      _accept(
        await _remote.signInWithPin(
          userId: userId,
          pin: pin,
          deviceToken: await _local.deviceToken() ?? '',
        ),
      );

  @override
  Future<void> resendVerification(String email) =>
      _remote.resendVerification(email);

  @override
  Future<void> requestPasswordReset(String email) =>
      _remote.requestPasswordReset(email);

  @override
  Future<void> restore() async {
    SessionModel? session;
    try {
      session = await _local.session();
    } on Object {
      // The storage cannot be read. Signing in again writes it anew.
    }
    _remote.useToken(session?.token);
    _setStatus(session == null ? const SessionNone() : SessionActive(session));
  }

  @override
  Future<void> refresh() async {
    final session = _status.session;
    if (session == null) return;
    final updated = SessionModel(
      token: session.token,
      context: await _remote.context(),
    );
    // Somebody else may have signed in while this waited. And if nothing
    // changed, nothing has to be built again.
    final current = _status.session;
    if (current?.token != updated.token || current == updated) return;
    _setStatus(SessionActive(updated));
    await _local.saveSession(updated);
  }

  @override
  Future<void> signOut() async {
    try {
      await _remote.signOut();
    } on AppFailure {
      // Offline. The local session still ends.
    }
    await _forget(const SessionNone());
  }

  @override
  Future<void> endSession(SessionEnd reason) => _forget(SessionNone(reason));

  Future<void> _forget(SessionNone status) async {
    _remote.useToken(null);
    // Before the first wait, so a refresh that ends now saves nothing.
    _setStatus(status);
    await _local.saveSession(null);
  }

  Future<SignInResult> _accept(SignInModel answer) async {
    if (answer.deviceToken case final token?) {
      await _local.saveDeviceToken(token);
    }
    if (answer.session case final session?) {
      _remote.useToken(session.token);
      await _local.saveSession(session);
      _setStatus(SessionActive(session));
    }
    return answer.result;
  }

  Future<void> dispose() => _changes.close();
}
