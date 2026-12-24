import '../../domain/entities/role.dart';

class RoleModel extends Role {
  RoleModel.fromJson(Map<String, dynamic> json)
    : super(
        id: json['id'] as String,
        name: json['name'] as String,
        isSystem: json['is_system'] as bool,
        permissions: (json['permissions'] as List).cast<String>().toSet(),
      );
}

class PermissionInfoModel extends PermissionInfo {
  PermissionInfoModel.fromJson(Map<String, dynamic> json)
    : super(
        name: json['name'] as String,
        label: json['label'] as String,
        group: json['group'] as String,
      );
}
