import '../core/config/app_config.dart';
import '../core/di.dart';
import '../core/network/api_client.dart';
import '../core/storage/secure_store.dart';
import '../features/account/account_injection.dart';
import '../features/admin/admin_injection.dart';
import '../features/auth/auth_injection.dart';
import '../features/notes/notes_injection.dart';
import 'router.dart';

/// Connects all parts of the app. This and the `<feature>_injection.dart`
/// files are the only places that know which class stands behind an interface.
///
/// A test passes its own [store] and [api].
void registerApp({SecureStore? store, ApiClient? api}) {
  di
    ..registerLazySingleton<SecureStore>(
      () => store ?? const PlatformSecureStore(),
    )
    ..registerLazySingleton(
      () => api ?? ApiClient(baseUrl: AppConfig.apiBaseUrl),
    )
    ..registerLazySingleton(
      () => createRouter(di()),
      dispose: (router) => router.dispose(),
    );
  registerAuth(di);
  registerAccount(di);
  registerAdmin(di);
  registerNotes(di);
  // make_feature adds features here.
}
