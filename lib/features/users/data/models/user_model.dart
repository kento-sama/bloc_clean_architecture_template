import 'package:clean_bloc/features/users/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.firstName,
    required super.middleName,
    required super.lastName,
    required super.email,
    required super.roles,
    required super.status,
  });

  factory UserModel.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id == null) {
      throw const FormatException(
        'A user returned by the API must have an id.',
      );
    }
    if (!json.containsKey('roles')) {
      throw const FormatException('The users API must return roles.');
    }
    return UserModel(
      id: id.toString(),
      firstName: json['first_name']?.toString() ?? '',
      middleName: json['middle_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      roles: _requiredNames(json['roles'], 'roles'),
      status: json['status']?.toString() ?? 'active',
    );
  }

  static List<String> _requiredNames(Object? values, String field) {
    if (values is! List) {
      throw FormatException('The users API must return $field as a list.');
    }
    return values
        .map(
          (value) => value is Map ? value['name']?.toString() ?? '' : '$value',
        )
        .where((name) => name.isNotEmpty)
        .toList();
  }
}
