import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_bloc/core/data/app_dependencies.dart';
import 'package:clean_bloc/core/presentation/app_feature.dart';
import 'package:clean_bloc/features/permissions/data/datasources/permission_remote_data_source.dart';
import 'package:clean_bloc/features/permissions/data/repositories/permission_repository_impl.dart';
import 'package:clean_bloc/features/permissions/presentation/cubits/permission_cubit.dart';
import 'package:clean_bloc/features/roles/data/datasources/role_remote_data_source.dart';
import 'package:clean_bloc/features/roles/data/repositories/role_repository_impl.dart';
import 'package:clean_bloc/features/roles/domain/entities/role.dart';
import 'package:clean_bloc/features/roles/presentation/cubits/role_cubit.dart';
import 'package:clean_bloc/features/roles/presentation/screens/role_form_page.dart';
import 'package:clean_bloc/features/roles/presentation/screens/role_page.dart';
import 'package:clean_bloc/features/roles/role_config.dart';

// Registers this module with the app router and dashboard.
const roleFeature = AppFeature(
  title: roleTitle,
  path: rolePath,
  listPermission: roleListPermission,
  icon: Icons.badge_outlined,
  pageBuilder: _buildRolePage,
);

Widget _buildRolePage(BuildContext context) =>
    BlocProvider(create: (_) => _roleCubit(context), child: const RolePage());

Widget buildRoleFormPage(BuildContext context, Role? role) => MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => _roleCubit(context, loadOnCreate: false)),
    BlocProvider(
      create: (_) => PermissionCubit(
        PermissionRepositoryImpl(
          PermissionRemoteDataSource(context.read<AppDependencies>().dio),
        ),
      ),
    ),
  ],
  child: RoleFormPage(role: role),
);

RoleCubit _roleCubit(BuildContext context, {bool loadOnCreate = true}) =>
    RoleCubit(
      RoleRepositoryImpl(
        RoleRemoteDataSource(context.read<AppDependencies>().dio),
      ),
      loadOnCreate: loadOnCreate,
    );
