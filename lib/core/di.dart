import 'package:get_it/get_it.dart';

/// Hands out repositories, use cases and blocs. Each feature registers its own
/// in `<feature>_injection.dart`, and `lib/app/injection.dart` calls them all.
///
/// Only screens ask it, when they create their bloc. Everything else gets what
/// it needs through its constructor, so a test can pass something else.
final di = GetIt.instance;
