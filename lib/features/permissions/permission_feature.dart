import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clean_bloc/core/data/app_dependencies.dart';
import 'package:clean_bloc/core/presentation/app_feature.dart';
import 'package:clean_bloc/features/permissions/data/datasources/permission_remote_data_source.dart';
import 'package:clean_bloc/features/permissions/data/repositories/permission_repository_impl.dart';
import 'package:clean_bloc/features/permissions/domain/entities/permission.dart';
import 'package:clean_bloc/features/permissions/permission_config.dart';
import 'package:clean_bloc/features/permissions/presentation/cubits/permission_cubit.dart';
import 'package:clean_bloc/features/permissions/presentation/screens/permission_form_page.dart';
import 'package:clean_bloc/features/permissions/presentation/screens/permission_page.dart';

// Registers this module with the app router and dashboard.
const permissionFeature = AppFeature(
  title: permissionTitle,
  path: permissionPath,
  listPermission: permissionListPermission,
  icon: Icons.key_outlined,
  pageBuilder: _buildPermissionPage,
);

Widget _buildPermissionPage(BuildContext context) => BlocProvider(
  create: (_) => _permissionCubit(context),
  child: const PermissionPage(),
);

Widget buildPermissionFormPage(BuildContext context, Permission? permission) =>
    BlocProvider(
      create: (_) => _permissionCubit(context, loadOnCreate: false),
      child: PermissionFormPage(permission: permission),
    );

PermissionCubit _permissionCubit(
  BuildContext context, {
  bool loadOnCreate = true,
}) => PermissionCubit(
  PermissionRepositoryImpl(
    PermissionRemoteDataSource(context.read<AppDependencies>().dio),
  ),
  loadOnCreate: loadOnCreate,
);
