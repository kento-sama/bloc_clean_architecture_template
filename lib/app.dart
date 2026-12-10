import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_bloc/core/routing/app_router.dart';
import 'package:clean_bloc/core/data/app_dependencies.dart';
import 'package:clean_bloc/features/auth/presentation/cubits/auth_cubit.dart';

import 'package:clean_bloc/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:clean_bloc/features/auth/data/repositories/auth_repository_impl.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // These fields create one long-lived instance of each shared Cubit. Recreating
  // them below would discard session/list state on every rebuild.
  final dependencies = AppDependencies();
  late final authCubit = AuthCubit(
    AuthRepositoryImpl(
      AuthRemoteDataSource(dependencies.dio),
      dependencies.tokenStorage,
    ),
  );
  late final routerSetup = createAppRouter(authCubit);
  late final router = routerSetup.router;

  @override
  void dispose() {
    routerSetup.authSubscription.cancel();
    router.dispose();
    authCubit.close();
    dependencies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: dependencies,
      child: BlocProvider.value(
        value: authCubit,
        child: MaterialApp.router(
          title: 'BLoC Clean Architecture Template',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF3659D9),
            ),
            useMaterial3: true,
          ),
          routerConfig: router,
        ),
      ),
    );
  }
}
