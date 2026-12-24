import 'package:equatable/equatable.dart';

class Role extends Equatable {
  const Role({
    required this.id,
    required this.name,
    required this.isSystem,
    required this.permissions,
  });

  final String id;
  final String name;
  final bool isSystem;
  final Set<String> permissions;

  /// Always has every permission, also new ones.
  bool get isSuperAdmin => name == 'superadmin';

  /// The server protects these, so an owner cannot lock themselves out.
  bool get isProtected => isSuperAdmin || name == 'owner';

  @override
  List<Object?> get props => [id, name, isSystem, permissions];
}

/// A permission as people read it.
class PermissionInfo extends Equatable {
  const PermissionInfo({
    required this.name,
    required this.label,
    required this.group,
  });

  final String name;
  final String label;
  final String group;

  @override
  List<Object?> get props => [name, label, group];
}
