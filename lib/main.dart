import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app/app.dart';
import 'app/error_observer.dart';
import 'app/injection.dart';
import 'core/di.dart';
import 'features/auth/presentation/bloc/session_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = const ErrorObserver();
  registerApp();
  di<SessionBloc>().add(const SessionStarted());
  runApp(const App());
}
