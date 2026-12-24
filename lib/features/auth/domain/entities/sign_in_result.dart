import 'package:equatable/equatable.dart';

/// What a sign-in leads to.
sealed class SignInResult extends Equatable {
  const SignInResult();

  @override
  List<Object?> get props => [];
}

/// The session itself arrives through WatchSession.
class SignedIn extends SignInResult {
  const SignedIn();
}

class CodeRequired extends SignInResult {
  const CodeRequired({required this.challengeId, required this.method});

  final String challengeId;

  /// `email` or `authenticator`.
  final String method;

  @override
  List<Object?> get props => [challengeId, method];
}

class EmailUnverified extends SignInResult {
  const EmailUnverified(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

/// The person asked to delete this account. They are not signed in until they
/// choose to keep it.
class AccountLeaving extends SignInResult {
  const AccountLeaving({
    required this.ticket,
    required this.dueAt,
    required this.deletesOrganization,
  });

  /// Proves the sign-in for a few minutes, so nothing has to be typed again.
  final String ticket;
  final DateTime dueAt;
  final bool deletesOrganization;

  @override
  List<Object?> get props => [ticket, dueAt, deletesOrganization];
}
