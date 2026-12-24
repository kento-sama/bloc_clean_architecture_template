import 'package:equatable/equatable.dart';

import '../../../../core/access/access_control.dart';
import 'session.dart';

/// Whether somebody is signed in.
sealed class SessionStatus extends Equatable {
  const SessionStatus();

  /// Null when nobody is signed in.
  Session? get session => null;

  /// No rights when nobody is signed in.
  AccessControl get access => session?.access ?? AccessControl.none;

  @override
  List<Object?> get props => [];
}

/// The app starts and looks for the session of the last run.
class SessionUnknown extends SessionStatus {
  const SessionUnknown();
}

class SessionActive extends SessionStatus {
  const SessionActive(this.session);

  @override
  final Session session;

  @override
  List<Object?> get props => [session];
}

class SessionNone extends SessionStatus {
  const SessionNone([this.reason]);

  /// Null when the person signed out, or was not signed in before.
  final SessionEnd? reason;

  @override
  List<Object?> get props => [reason];
}

/// Why a session ended, when the sign-in screen has to explain it.
sealed class SessionEnd extends Equatable {
  const SessionEnd();

  @override
  List<Object?> get props => [];
}

/// The server refused the token: access was removed or the session expired.
class EndedByServer extends SessionEnd {
  const EndedByServer();
}

/// The person asked to delete their account.
class EndedByDeletion extends SessionEnd {
  const EndedByDeletion({
    required this.dueAt,
    required this.deletesOrganization,
  });

  final DateTime dueAt;
  final bool deletesOrganization;

  @override
  List<Object?> get props => [dueAt, deletesOrganization];
}
