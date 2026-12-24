import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/app_failure.dart';

mixin DescribesErrors<S> on BlocBase<S> {
  /// The text for the person. Only an [AppFailure] is expected, so anything
  /// else also goes to the [BlocObserver] and is not lost.
  @protected
  String describe(Object error, StackTrace stackTrace) {
    if (error is! AppFailure) addError(error, stackTrace);
    return AppFailure.describe(error);
  }
}
