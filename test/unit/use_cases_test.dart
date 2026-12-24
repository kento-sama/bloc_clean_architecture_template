import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter_app/core/error/app_failure.dart';
import 'package:starter_app/features/account/domain/entities/deletion.dart';
import 'package:starter_app/features/account/domain/repositories/account_repository.dart';
import 'package:starter_app/features/account/domain/usecases/credentials.dart';
import 'package:starter_app/features/account/domain/usecases/delete_account.dart';
import 'package:starter_app/features/admin/domain/entities/member.dart';
import 'package:starter_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:starter_app/features/admin/domain/usecases/member_use_cases.dart';
import 'package:starter_app/features/admin/domain/usecases/update_organization.dart';
import 'package:starter_app/features/auth/domain/entities/session_status.dart';
import 'package:starter_app/features/auth/domain/repositories/auth_repository.dart';

import '../support/harness.dart';

class _Account extends Mock implements AccountRepository {}

class _Admin extends Mock implements AdminRepository {}

class _Auth extends Mock implements AuthRepository {}

/// The use cases that decide something themselves.
void main() {
  late _Account account;
  late _Admin admin;
  late _Auth auth;
  setUp(() {
    account = _Account();
    admin = _Admin();
    auth = _Auth();
  });

  test('a PIN has 4 to 6 digits', () async {
    when(() => account.setPin(any())).thenAnswer((_) async {});
    for (final pin in ['123', '1234567', '12a4', '']) {
      await expectLater(SetPin(account)(pin), failsWith('invalid_pin'));
    }
    verifyNever(() => account.setPin(any()));
    await SetPin(account)('1234');
    verify(() => account.setPin('1234')).called(1);
  });

  test('a member needs a role', () async {
    const draft = MemberDraft(name: 'Ben', roleId: null);
    await expectLater(SaveMember(admin)(draft), failsWith('role_missing'));
    verifyZeroInteractions(admin);
  });

  test('deleting the account signs out and says until when', () async {
    final dueAt = DateTime(2027, 1, 22);
    when(() => account.requestDeletion('right', deletesOrganization: true))
        .thenAnswer((_) async => dueAt);
    final end = EndedByDeletion(dueAt: dueAt, deletesOrganization: true);
    when(() => auth.endSession(end)).thenAnswer((_) async {});

    final result = await DeleteAccount(account, auth)(
      'right',
      deletesOrganization: true,
    );
    expect(result, const DeletionStarted());
    verify(() => auth.endSession(end)).called(1);
  });

  test(
    'nothing ends when the owners changed or the password is wrong',
    () async {
      final delete = DeleteAccount(account, auth);
      when(
        () => account.requestDeletion('right', deletesOrganization: true),
      ).thenThrow(const AppFailure('deletion_changed', 'The owners changed.'));
      expect(
        await delete('right', deletesOrganization: true),
        const DeletionChanged('The owners changed.'),
      );
      when(() => account.requestDeletion('wrong', deletesOrganization: true))
          .thenThrow(const AppFailure('validation_failed', 'Wrong password.'));
      await expectLater(
        delete('wrong', deletesOrganization: true),
        failsWith('validation_failed'),
      );
      verifyZeroInteractions(auth);
    },
  );

  test('a saved organization stays saved when the refresh fails', () async {
    when(() => admin.updateOrganization(name: 'New Office'))
        .thenAnswer((_) async {});
    when(() => auth.refresh()).thenThrow(const AppFailure.offline());
    await UpdateOrganization(admin, auth)(name: 'New Office');
    verify(() => auth.refresh()).called(1);
  });
}
