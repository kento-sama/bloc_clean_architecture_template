import 'package:equatable/equatable.dart';

/// Decides what the signed-in person may do in the app. The server decides
/// again for every request, so this only keeps the screens honest.
///
/// Every check in the app goes through [can], so a superadmin is unrestricted
/// everywhere.
class AccessControl extends Equatable {
  const AccessControl({this.isSuperAdmin = false, this.permissions = const {}});

  /// Nobody is signed in.
  static const none = AccessControl();

  final bool isSuperAdmin;
  final Set<String> permissions;

  bool can(String permission) =>
      isSuperAdmin || permissions.contains(permission);

  bool allows(AccessRule rule) => rule.permissions.every(can);

  @override
  List<Object?> get props => [isSuperAdmin, permissions];
}

/// What a screen or button needs: all [permissions]. None means that every
/// signed-in person may use it.
class AccessRule {
  const AccessRule([this.permissions = const []]);

  final List<String> permissions;
}
