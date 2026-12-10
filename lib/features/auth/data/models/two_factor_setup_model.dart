import 'package:clean_bloc/features/auth/domain/entities/two_factor_setup.dart';

class TwoFactorSetupModel extends TwoFactorSetup {
  // Validate enrollment data before it reaches the security UI.
  const TwoFactorSetupModel({
    required super.method,
    super.secret,
    super.provisioningUri,
  });

  factory TwoFactorSetupModel.fromJson(Map<String, Object?> json) {
    final secret = json['secret'];
    final provisioningUri =
        json['otpauth_uri'] ?? json['provisioning_uri'] ?? json['qr_code_uri'];
    if ((secret != null && secret is! String) ||
        (provisioningUri != null && provisioningUri is! String)) {
      throw const FormatException(
        'The two-factor setup API returned invalid authenticator data.',
      );
    }
    return TwoFactorSetupModel(
      method: json['method']?.toString() ?? 'authenticator',
      secret: secret as String?,
      provisioningUri: provisioningUri as String?,
    );
  }
}
