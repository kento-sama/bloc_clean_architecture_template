import '../../domain/entities/account.dart';
import '../../domain/entities/deletion.dart';

class AccountSecurityModel extends AccountSecurity {
  AccountSecurityModel.fromJson(Map<String, dynamic> json)
    : super(
        email: json['email'] as String,
        twoFactorMethod: json['two_factor_method'] as String?,
      );
}

class AccountSessionModel extends AccountSession {
  AccountSessionModel.fromJson(Map<String, dynamic> json)
    : super(
        id: json['id'] as String,
        description: [
          json['user_agent'],
          json['ip_address'],
        ].whereType<String>().join(' · '),
        isCurrent: json['current'] == true,
        lastUsedAt: DateTime.tryParse(json['last_active_at'] as String? ?? '')
            ?.toLocal(),
      );
}

class DeletionPreviewModel extends DeletionPreview {
  DeletionPreviewModel.fromJson(Map<String, dynamic> json)
    : super(
        deletesOrganization: json['deletes_organization'] as bool,
        days: json['days'] as int,
      );
}
