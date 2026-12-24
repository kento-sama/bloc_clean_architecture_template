import '../../domain/entities/sign_in_result.dart';
import 'session_model.dart';

/// The answer to a sign-in: either [session], or a [result] that says what is
/// still missing.
class SignInModel {
  const SignInModel._({this.session, this.deviceToken, required this.result});

  factory SignInModel.fromJson(Map<String, dynamic> json) => switch (json) {
    {'two_factor': final Map<String, dynamic> challenge} => SignInModel._(
      result: CodeRequired(
        challengeId: challenge['challenge_id'] as String,
        method: challenge['method'] as String,
      ),
    ),
    {'deletion': final Map<String, dynamic> deletion} => SignInModel._(
      result: AccountLeaving(
        ticket: deletion['ticket'] as String,
        dueAt: DateTime.parse(deletion['due_at'] as String).toLocal(),
        deletesOrganization: deletion['deletes_organization'] as bool,
      ),
    ),
    _ => SignInModel._(
      session: SessionModel.fromJson(json),
      deviceToken: json['device_token'] as String?,
      result: const SignedIn(),
    ),
  };

  final SessionModel? session;

  /// Proves that this device is known, for the sign-in with a PIN.
  final String? deviceToken;
  final SignInResult result;
}
