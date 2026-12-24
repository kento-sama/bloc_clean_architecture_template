import 'package:equatable/equatable.dart';

class Member extends Equatable {
  const Member({
    required this.id,
    required this.name,
    required this.email,
    required this.isActive,
    required this.hasPin,
    required this.hasAccount,
    required this.roleId,
    required this.roleName,
    required this.permissions,
  });

  final String id;
  final String name;
  final String? email;
  final bool isActive;
  final bool hasPin;

  /// Has signed in with their own central-auth account.
  final bool hasAccount;
  final String? roleId;
  final String? roleName;

  /// Granted to this person on top of the role.
  final Set<String> permissions;

  @override
  List<Object?> get props => [
    id, name, email, isActive, hasPin, hasAccount, roleId, roleName, //
    permissions,
  ];
}

/// What somebody filled in about a member.
class MemberDraft extends Equatable {
  const MemberDraft({
    required this.name,
    required this.roleId,
    this.email,
    this.pin,
    this.permissions = const {},
    this.isActive = true,
  });

  final String name;

  /// Null when nobody has chosen one yet.
  final String? roleId;
  final String? email;

  /// Null keeps the current PIN.
  final String? pin;
  final Set<String> permissions;
  final bool isActive;

  @override
  List<Object?> get props => [name, roleId, email, pin, permissions, isActive];
}
