import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import '../features/account/presentation/screens/account_screen.dart';
import '../features/admin/presentation/screens/members_screen.dart';
import '../features/admin/presentation/screens/organization_screen.dart';
import '../features/admin/presentation/screens/roles_screen.dart';
import '../features/auth/domain/entities/session_status.dart';
import '../features/auth/presentation/bloc/session_bloc.dart';
import '../features/auth/presentation/screens/account_help_screens.dart';
import '../features/auth/presentation/screens/code_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/pin_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/home/home_screen.dart';
import '../features/notes/presentation/screens/notes_screen.dart';
import 'more_screen.dart';
import 'route_access.dart';
import 'shell.dart';

const _splash = '/';
const _publicPaths = {
  '/login', '/register', '/join', '/verify', '/code', '/forgot', //
  if (AppConfig.pinSignIn) '/pin',
};

GoRouter createRouter(SessionBloc sessions) => GoRouter(
  initialLocation: _splash,
  // Sign-in, sign-out and changed rights are all checked again at once.
  refreshListenable: _Changes(sessions.stream),
  redirect: (context, state) {
    final status = sessions.state;
    final path = state.uri.path;
    return switch (status) {
      SessionUnknown() => path == _splash ? null : _splash,
      SessionNone() => _publicPaths.contains(path) ? null : '/login',
      SessionActive() =>
        path != _splash &&
                !_publicPaths.contains(path) &&
                canOpen(path, status.access)
            ? null
            : homePath,
    };
  },
  routes: [
    GoRoute(path: _splash, builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (_, _) => const RegisterScreen(joinsOrganization: false),
    ),
    GoRoute(
      path: '/join',
      builder: (_, _) => const RegisterScreen(joinsOrganization: true),
    ),
    GoRoute(
      path: '/verify',
      builder: (_, state) =>
          VerifyEmailScreen(email: state.uri.queryParameters['email'] ?? ''),
    ),
    GoRoute(
      path: '/code',
      builder: (_, state) => CodeScreen(
        challengeId: state.uri.queryParameters['challenge'] ?? '',
        byEmail: state.uri.queryParameters['method'] == 'email',
      ),
    ),
    GoRoute(path: '/forgot', builder: (_, _) => const ForgotPasswordScreen()),
    if (AppConfig.pinSignIn)
      GoRoute(path: '/pin', builder: (_, _) => const PinScreen()),
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/notes', builder: (_, _) => const NotesScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/more',
              builder: (_, _) => const MoreScreen(),
              routes: [
                for (final (path, screen) in const <(String, Widget)>[
                  ('members', MembersScreen()),
                  ('roles', RolesScreen()),
                  ('organization', OrganizationScreen()),
                  ('account', AccountScreen()),
                  // make_feature adds entries here.
                ])
                  GoRoute(path: path, builder: (_, _) => screen),
              ],
            ),
          ],
        ),
        // make_feature adds tabs here. The order of the menu is in shell.dart.
      ],
    ),
  ],
);

/// Tells the router about every event of a stream.
class _Changes extends ChangeNotifier {
  _Changes(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
