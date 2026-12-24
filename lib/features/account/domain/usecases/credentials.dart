import '../../../../core/error/app_failure.dart';
import '../repositories/account_repository.dart';

/// Signs the person out on all other devices.
class ChangePassword {
  const ChangePassword(this._account);

  final AccountRepository _account;

  Future<void> call({
    required String current,
    required String password,
    required String confirmation,
  }) => _account.changePassword(
    current: current,
    password: password,
    confirmation: confirmation,
  );
}

class SetPin {
  const SetPin(this._account);

  final AccountRepository _account;

  Future<void> call(String pin) async {
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      throw const AppFailure('invalid_pin', 'A PIN has 4 to 6 digits.');
    }
    await _account.setPin(pin);
  }
}
