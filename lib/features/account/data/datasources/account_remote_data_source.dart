import '../../../../core/network/api_client.dart';
import '../models/account_models.dart';

class AccountRemoteDataSource {
  const AccountRemoteDataSource(this._api);

  final ApiClient _api;

  Future<AccountSecurityModel> security() async =>
      AccountSecurityModel.fromJson(
        await _api.get('/auth/security') as Map<String, dynamic>,
      );

  Future<void> changePassword({
    required String current,
    required String password,
    required String confirmation,
  }) => _api.post(
    '/auth/password/change',
    data: {
      'current_password': current,
      'password': password,
      'password_confirmation': confirmation,
    },
  );

  /// The secret, or null when nothing has to be confirmed.
  Future<String?> enableTwoFactor(String password, String method) async {
    final json = await _api.post(
      '/auth/two-factor',
      data: {'password': password, 'method': method},
    ) as Map<String, dynamic>;
    return json['confirmation_required'] == true
        ? json['secret'] as String
        : null;
  }

  Future<List<String>> confirmTwoFactor(String code) async {
    final json = await _api.post(
      '/auth/two-factor/confirm',
      data: {'code': code},
    ) as Map<String, dynamic>;
    return (json['recovery_codes'] as List).cast<String>();
  }

  Future<void> disableTwoFactor(String password) =>
      _api.delete('/auth/two-factor', data: {'password': password});

  Future<List<AccountSessionModel>> sessions() async {
    final sessions = await _api.get('/auth/sessions') as List;
    return [
      for (final json in sessions.cast<Map<String, dynamic>>())
        AccountSessionModel.fromJson(json),
    ];
  }

  Future<void> endSession(String id) => _api.delete('/auth/sessions/$id');

  Future<void> endOtherSessions() => _api.delete('/auth/sessions');

  Future<void> setPin(String pin) => _api.put('/me/pin', data: {'pin': pin});

  Future<DeletionPreviewModel> previewDeletion() async =>
      DeletionPreviewModel.fromJson(
        await _api.get('/auth/deletion') as Map<String, dynamic>,
      );

  /// The day of the deletion.
  Future<DateTime> requestDeletion(
    String password, {
    required bool deletesOrganization,
  }) async {
    final json = await _api.post(
      '/auth/deletion',
      data: {'password': password, 'deletes_organization': deletesOrganization},
    ) as Map<String, dynamic>;
    return DateTime.parse(json['due_at'] as String).toLocal();
  }
}
