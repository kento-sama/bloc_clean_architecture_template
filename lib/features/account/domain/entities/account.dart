import 'package:equatable/equatable.dart';

class AccountSecurity extends Equatable {
  const AccountSecurity({required this.email, required this.twoFactorMethod});

  final String email;

  /// `email`, `authenticator` or null.
  final String? twoFactorMethod;

  @override
  List<Object?> get props => [email, twoFactorMethod];
}

/// A device on which the person is signed in.
class AccountSession extends Equatable {
  const AccountSession({
    required this.id,
    required this.description,
    required this.isCurrent,
    this.lastUsedAt,
  });

  final String id;
  final String description;
  final bool isCurrent;
  final DateTime? lastUsedAt;

  @override
  List<Object?> get props => [id, description, isCurrent, lastUsedAt];
}
