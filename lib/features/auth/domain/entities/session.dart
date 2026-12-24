import 'package:equatable/equatable.dart';

import '../../../../core/access/access_control.dart';

/// The signed-in person, their organization and their rights.
class Session extends Equatable {
  const Session({
    required this.token,
    required this.user,
    required this.organization,
    required this.isPinSession,
    required this.access,
  });

  final String token;
  final SessionUser user;
  final OrganizationInfo organization;

  /// PIN sessions cannot change passwords or two-factor settings.
  final bool isPinSession;
  final AccessControl access;

  @override
  List<Object?> get props => [token, user, organization, isPinSession, access];
}

class SessionUser extends Equatable {
  const SessionUser({
    required this.id,
    required this.name,
    required this.email,
    required this.roles,
  });

  final String id;
  final String name;
  final String? email;
  final List<String> roles;

  @override
  List<Object?> get props => [id, name, email, roles];
}

/// Add the settings that your organizations have here, and read them in
/// SessionModel.
class OrganizationInfo extends Equatable {
  const OrganizationInfo({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
