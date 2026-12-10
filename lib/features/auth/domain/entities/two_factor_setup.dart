class TwoFactorSetup {
  // This domain entity carries only the information required for enrollment.
  const TwoFactorSetup({
    required this.method,
    this.secret,
    this.provisioningUri,
  });

  final String method;
  final String? secret;
  final String? provisioningUri;
}
