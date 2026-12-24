import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:starter_app/app/app.dart';
import 'package:starter_app/app/error_observer.dart';
import 'package:starter_app/app/injection.dart';
import 'package:starter_app/core/di.dart';
import 'package:starter_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:starter_app/features/auth/data/models/session_model.dart';
import 'package:starter_app/features/auth/presentation/bloc/session_bloc.dart';

import 'harness.dart';

/// The whole app with a storage and a server in memory.
class TestApp {
  TestApp(this.tester, {Responder? api}) : api = FakeApi(api ?? _offline);

  static Object? _offline(String method, String path, _, Uri uri) =>
      throw const ConnectionLost();

  final WidgetTester tester;
  final FakeApi api;
  final store = MemorySecureStore();

  String get path => di<GoRouter>().state.uri.path;

  Future<void> start({
    SessionModel? session,
    Size size = const Size(1200, 900),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (session != null) await AuthLocalDataSource(store).saveSession(session);

    // An error that a bloc does not expect fails the test.
    Bloc.observer = const ErrorObserver();
    // A test that failed did not stop its app.
    await di.reset();
    registerApp(store: store, api: api.client());
    di<SessionBloc>().add(const SessionStarted());
    await tester.pumpWidget(const App());
    await settle();
  }

  /// A spinner never settles, so pump a fixed number of frames.
  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(String path) async {
    di<GoRouter>().go(path);
    await settle();
  }

  Future<void> tap(Object target) async {
    final finder = target is Finder ? target : find.text(target as String);
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle();
  }

  /// Ends timers before the test framework checks for leaks, and forgets
  /// everything, so the next test starts from nothing.
  Future<void> stop() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await di.reset();
    await tester.pump(const Duration(seconds: 1));
  }
}
