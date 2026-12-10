import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_bloc/core/data/app_dependencies.dart';
import 'package:clean_bloc/core/presentation/app_feature.dart';
import 'package:clean_bloc/features/roles/data/datasources/role_remote_data_source.dart';
import 'package:clean_bloc/features/roles/data/repositories/role_repository_impl.dart';
import 'package:clean_bloc/features/roles/presentation/cubits/role_cubit.dart';
import 'package:clean_bloc/features/users/data/datasources/user_remote_data_source.dart';
import 'package:clean_bloc/features/users/data/repositories/user_repository_impl.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';
import 'package:clean_bloc/features/users/presentation/cubits/user_cubit.dart';
import 'package:clean_bloc/features/users/presentation/screens/user_form_page.dart';
import 'package:clean_bloc/features/users/presentation/screens/user_page.dart';
import 'package:clean_bloc/features/users/presentation/screens/user_roles_page.dart';
import 'package:clean_bloc/features/users/user_config.dart';

// Registers this module with the app router and dashboard.
const userFeature = AppFeature(
  title: userTitle,
  path: userPath,
  listPermission: userListPermission,
  icon: Icons.people_outline,
  pageBuilder: _buildUserPage,
);

Widget _buildUserPage(BuildContext context) =>
    BlocProvider(create: (_) => _userCubit(context), child: const UserPage());

Widget buildUserFormPage(BuildContext context, User user) => BlocProvider(
  create: (_) => _userCubit(context, loadOnCreate: false),
  child: UserFormPage(user: user),
);

Widget buildUserRolesPage(BuildContext context, User user) => MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => _userCubit(context, loadOnCreate: false)),
    BlocProvider(
      create: (_) => RoleCubit(
        RoleRepositoryImpl(
          RoleRemoteDataSource(context.read<AppDependencies>().dio),
        ),
      ),
    ),
  ],
  child: UserRolesPage(user: user),
);

UserCubit _userCubit(BuildContext context, {bool loadOnCreate = true}) =>
    UserCubit(
      UserRepositoryImpl(
        UserRemoteDataSource(context.read<AppDependencies>().dio),
      ),
      loadOnCreate: loadOnCreate,
    );
