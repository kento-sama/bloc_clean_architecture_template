import 'dart:convert';

import '../../../../core/access/access_control.dart';
import '../../domain/entities/session.dart';

/// A [Session] that remembers the server's answer as it came, so it can be
/// stored for the next start.
class SessionModel extends Session {
  SessionModel({required super.token, required this.context})
    : super(
        user: _user(context['user'] as Map<String, dynamic>),
        organization: _organization(
          context['organization'] as Map<String, dynamic>,
        ),
        isPinSession: switch (context['session']) {
          {'kind': 'pin'} => true,
          _ => false,
        },
        access: AccessControl(
          isSuperAdmin:
              (context['user'] as Map<String, dynamic>)['is_superadmin']
                  as bool,
          permissions: (context['permissions'] as List).cast<String>().toSet(),
        ),
      );

  factory SessionModel.fromJson(Map<String, dynamic> json) => SessionModel(
    token: json['token'] as String,
    context: json['context'] as Map<String, dynamic>,
  );

  /// The answer of `GET /me`.
  final Map<String, dynamic> context;

  Map<String, dynamic> toJson() => {'token': token, 'context': context};

  static SessionUser _user(Map<String, dynamic> json) => SessionUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String?,
    roles: (json['roles'] as List).cast<String>(),
  );

  static OrganizationInfo _organization(Map<String, dynamic> json) =>
      OrganizationInfo(id: json['id'] as String, name: json['name'] as String);

  /// The whole answer counts, so a new setting is noticed as well.
  @override
  List<Object?> get props => [token, jsonEncode(context)];
}
