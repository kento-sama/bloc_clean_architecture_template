import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Hears about errors in blocs that nobody expected. An AppFailure is expected
/// and does not come here. Send them to your crash reporting from here.
class ErrorObserver extends BlocObserver {
  const ErrorObserver();

  @override
  void onError(BlocBase<Object?> bloc, Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: '${bloc.runtimeType}',
      ),
    );
    super.onError(bloc, error, stackTrace);
  }
}
