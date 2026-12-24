import 'package:get_it/get_it.dart';

import 'data/datasources/account_remote_data_source.dart';
import 'data/repositories/account_repository_impl.dart';
import 'domain/repositories/account_repository.dart';
import 'domain/usecases/account_sessions.dart';
import 'domain/usecases/credentials.dart';
import 'domain/usecases/delete_account.dart';
import 'domain/usecases/two_factor.dart';
import 'presentation/bloc/account_sessions_bloc.dart';
import 'presentation/bloc/credentials_bloc.dart';
import 'presentation/bloc/delete_account_bloc.dart';
import 'presentation/bloc/security_bloc.dart';
import 'presentation/bloc/two_factor_bloc.dart';

void registerAccount(GetIt di) {
  di
    ..registerLazySingleton<AccountRepository>(
      () => AccountRepositoryImpl(AccountRemoteDataSource(di())),
    )
    ..registerFactory(
      () => CredentialsBloc(
        changePassword: ChangePassword(di()),
        setPin: SetPin(di()),
      ),
    )
    ..registerFactory(
      () => SecurityBloc(
        getSecurity: GetAccountSecurity(di()),
        disableTwoFactor: DisableTwoFactor(di()),
      ),
    )
    ..registerFactory(() => EnableTwoFactorBloc(EnableTwoFactor(di())))
    ..registerFactory(() => ConfirmTwoFactorBloc(ConfirmTwoFactor(di())))
    ..registerFactory(
      () => AccountSessionsBloc(
        getSessions: GetAccountSessions(di()),
        endSession: EndAccountSession(di()),
        endOtherSessions: EndOtherAccountSessions(di()),
      ),
    )
    ..registerFactory(() => DeletionPreviewBloc(PreviewDeletion(di())))
    ..registerFactory(() => DeleteAccountBloc(DeleteAccount(di(), di())));
}
