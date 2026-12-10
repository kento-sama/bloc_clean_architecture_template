import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:clean_bloc/app_modules.dart';
import 'package:clean_bloc/core/routing/route_redirect.dart';
import 'package:clean_bloc/core/presentation/bloc_states.dart';
import 'package:clean_bloc/features/auth/domain/entities/auth_user.dart';
import 'package:clean_bloc/features/auth/presentation/screens/auth_page.dart';
import 'package:clean_bloc/features/auth/presentation/screens/account_page.dart';
import 'package:clean_bloc/features/auth/presentation/screens/account_security_page.dart';
import 'package:clean_bloc/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:clean_bloc/features/dashboard/presentation/screens/dashboard_page.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';
import 'package:clean_bloc/features/users/user_config.dart';
import 'package:clean_bloc/features/users/user_feature.dart';
import 'package:clean_bloc/features/roles/domain/entities/role.dart';
import 'package:clean_bloc/features/roles/role_config.dart';
import 'package:clean_bloc/features/roles/role_feature.dart';
import 'package:clean_bloc/features/permissions/domain/entities/permission.dart';
import 'package:clean_bloc/features/permissions/permission_config.dart';
import 'package:clean_bloc/features/permissions/permission_feature.dart';

({GoRouter router, StreamSubscription<LoadState<AuthUser?>> authSubscription})
createAppRouter(AuthCubit authCubit) {
  late final GoRouter router;
  router = GoRouter(
    redirect: (context, state) {
      // Guard the route graph with auth state and effective permissions.
      // Laravel remains the authoritative server-side authorization boundary.
      final auth = authCubit.state;
      final user = auth.value;
      final path = state.matchedLocation;
      return resolveAppRedirect(
        restoringSession: auth.isLoading,
        user: user,
        path: path,
        requestedPath: state.uri.toString(),
        pendingPath: state.uri.queryParameters['from'],
      );
    },
    routes: [
      GoRoute(path: '/loading', builder: (_, _) => const LoadingPage()),
      GoRoute(
        path: '/login',
        builder: (_, _) => const AuthPage(isSignup: false),
      ),
      GoRoute(
        path: '/signup',
        builder: (_, _) => const AuthPage(isSignup: true),
      ),
      GoRoute(path: '/dashboard', builder: (_, _) => const DashboardPage()),
      GoRoute(path: '/', redirect: (_, _) => '/dashboard'),
      GoRoute(path: '/account', builder: (_, _) => const AccountPage()),
      GoRoute(
        path: '/account/security',
        builder: (_, _) => const AccountSecurityPage(),
      ),
      for (final feature in appModules)
        GoRoute(
          path: feature.path,
          builder: (context, _) => feature.pageBuilder(context),
        ),
      GoRoute(
        path: '$userPath/:id/edit',
        redirect: (_, state) {
          if (authCubit.state.isLoading) return null;
          if (state.extra is! User) return userPath;
          return authCubit.state.value?.canAccess(userUpdatePermission) == true
              ? null
              : '/forbidden';
        },
        builder: (context, state) =>
            buildUserFormPage(context, state.extra as User),
      ),
      GoRoute(
        path: '$userPath/:id/roles',
        redirect: (_, state) {
          if (authCubit.state.isLoading) return null;
          if (state.extra is! User) return userPath;
          return authCubit.state.value?.canAccess(userAssignRolesPermission) ==
                      true &&
                  authCubit.state.value?.canAccess(roleListPermission) == true
              ? null
              : '/forbidden';
        },
        builder: (context, state) =>
            buildUserRolesPage(context, state.extra as User),
      ),
      GoRoute(
        path: '$rolePath/create',
        redirect: (_, _) {
          if (authCubit.state.isLoading) return null;
          return authCubit.state.value?.canAccess(roleCreatePermission) ==
                      true &&
                  authCubit.state.value?.canAccess(permissionListPermission) ==
                      true
              ? null
              : '/forbidden';
        },
        builder: (context, _) => buildRoleFormPage(context, null),
      ),
      GoRoute(
        path: '$rolePath/:id/edit',
        redirect: (_, state) {
          if (authCubit.state.isLoading) return null;
          if (state.extra is! Role) return rolePath;
          return authCubit.state.value?.canAccess(roleUpdatePermission) ==
                      true &&
                  authCubit.state.value?.canAccess(permissionListPermission) ==
                      true
              ? null
              : '/forbidden';
        },
        builder: (context, state) =>
            buildRoleFormPage(context, state.extra as Role),
      ),
      GoRoute(
        path: '$permissionPath/create',
        redirect: (_, _) {
          if (authCubit.state.isLoading) return null;
          return authCubit.state.value?.canAccess(permissionCreatePermission) ==
                  true
              ? null
              : '/forbidden';
        },
        builder: (context, _) => buildPermissionFormPage(context, null),
      ),
      GoRoute(
        path: '$permissionPath/:id/edit',
        redirect: (_, state) {
          if (authCubit.state.isLoading) return null;
          if (state.extra is! Permission) return permissionPath;
          return authCubit.state.value?.canAccess(permissionUpdatePermission) ==
                  true
              ? null
              : '/forbidden';
        },
        builder: (context, state) =>
            buildPermissionFormPage(context, state.extra as Permission),
      ),
      GoRoute(path: '/forbidden', builder: (_, _) => const ForbiddenPage()),
    ],
  );
  final authSubscription = authCubit.stream.listen((_) => router.refresh());
  return (router: router, authSubscription: authSubscription);
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});
  @override
  Widget build(context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class ForbiddenPage extends StatelessWidget {
  const ForbiddenPage({super.key});
  @override
  Widget build(context) => Scaffold(
    appBar: AppBar(title: const Text('Access denied')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Your account does not have permission to use this feature. '
          'If you think this is a mistake, contact an administrator.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
