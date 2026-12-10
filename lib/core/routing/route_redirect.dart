import 'package:clean_bloc/app_modules.dart';
import 'package:clean_bloc/features/auth/domain/entities/auth_user.dart';

String? resolveAppRedirect({
  required bool restoringSession,
  required AuthUser? user,
  required String path,
  String? requestedPath,
  String? pendingPath,
}) {
  final isAuthPage = path == '/login' || path == '/signup';
  if (restoringSession) {
    if (path == '/loading') return null;
    final destination = _safeInternalPath(requestedPath) ?? path;
    return '/loading?from=${Uri.encodeComponent(destination)}';
  }
  if (user == null) return isAuthPage ? null : '/login';
  if (isAuthPage) return '/dashboard';
  if (path == '/loading') {
    return _safeInternalPath(pendingPath) ?? '/dashboard';
  }

  final requiredPermission = appModules
      .where(
        (feature) =>
            path == feature.path || path.startsWith('${feature.path}/'),
      )
      .firstOrNull
      ?.listPermission;
  if (requiredPermission != null && !user.canAccess(requiredPermission)) {
    return '/forbidden';
  }
  return null;
}

String? _safeInternalPath(String? value) {
  if (value == null || value.isEmpty || value.startsWith('//')) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || uri.hasScheme || uri.host.isNotEmpty) return null;
  return uri.path.startsWith('/') && uri.path != '/loading' ? value : null;
}
