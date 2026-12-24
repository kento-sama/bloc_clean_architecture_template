import 'dart:async';

import 'package:get_it/get_it.dart';

import 'data/datasources/auth_local_data_source.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/session.dart';
import 'domain/usecases/sign_in.dart';
import 'domain/usecases/sign_up.dart';
import 'presentation/bloc/email_bloc.dart';
import 'presentation/bloc/pin_people_bloc.dart';
import 'presentation/bloc/session_bloc.dart';
import 'presentation/bloc/sign_in_bloc.dart';
import 'presentation/bloc/sign_up_bloc.dart';

void registerAuth(GetIt di) {
  di
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        AuthRemoteDataSource(di()),
        AuthLocalDataSource(di()),
      ),
      dispose: (auth) => unawaited((auth as AuthRepositoryImpl).dispose()),
    )
    // One for the whole app. The other blocs belong to one screen.
    ..registerLazySingleton(
      () => SessionBloc(
        watchSession: WatchSession(di()),
        restoreSession: RestoreSession(di()),
        refreshSession: RefreshSession(di()),
        signOut: SignOut(di()),
      ),
      dispose: (bloc) => unawaited(bloc.close()),
    )
    ..registerFactory(
      () => SignInBloc(
        signIn: SignIn(di()),
        verifyCode: VerifyCode(di()),
        signInWithPin: SignInWithPin(di()),
        keepAccount: KeepAccount(di()),
      ),
    )
    ..registerFactory(() => PinPeopleBloc(GetPinPeople(di())))
    ..registerFactory(
      () => SignUpBloc(
        createOrganization: CreateOrganization(di()),
        joinOrganization: JoinOrganization(di()),
      ),
    )
    ..registerFactory(
      () => EmailBloc(
        resendVerification: ResendVerification(di()),
        requestPasswordReset: RequestPasswordReset(di()),
      ),
    );
}
