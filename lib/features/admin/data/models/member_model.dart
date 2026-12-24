import '../../domain/entities/member.dart';

class MemberModel extends Member {
  const MemberModel._({
    required super.id,
    required super.name,
    required super.email,
    required super.isActive,
    required super.hasPin,
    required super.hasAccount,
    required super.roleId,
    required super.roleName,
    required super.permissions,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    final role = (json['roles'] as List)
        .cast<Map<String, dynamic>>()
        .firstOrNull;
    return MemberModel._(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      isActive: json['status'] == 'active',
      hasPin: json['has_pin'] as bool,
      hasAccount: json['has_account'] as bool,
      roleId: role?['id'] as String?,
      roleName: role?['name'] as String?,
      permissions: (json['permissions'] as List).cast<String>().toSet(),
    );
  }
}
