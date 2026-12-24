import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'describe_error.dart';

enum SubmitStatus { idle, busy, failed, done }

/// Something that the person sends. [result] is there when it is done, if the
/// server answers with something that the screen needs.
class SubmitState<T> extends Equatable {
  const SubmitState([this.status = SubmitStatus.idle])
    : error = null,
      result = null;

  const SubmitState.failed(String this.error)
    : status = SubmitStatus.failed,
      result = null;

  const SubmitState.done([this.result])
    : status = SubmitStatus.done,
      error = null;

  final SubmitStatus status;

  /// Text for the person.
  final String? error;
  final T? result;

  bool get isIdle => status == SubmitStatus.idle;
  bool get isBusy => status == SubmitStatus.busy;
  bool get isFailed => status == SubmitStatus.failed;
  bool get isDone => status == SubmitStatus.done;

  @override
  List<Object?> get props => [status, error, result];
}

/// A bloc behind the button of a form.
abstract class SubmitBloc<E, T> extends Bloc<E, SubmitState<T>>
    with DescribesErrors {
  // Without const, which would forget the T and make equal states differ.
  SubmitBloc() : super(SubmitState<T>());

  /// Register the event with `droppable()`, so a second tap does nothing while
  /// the first one is still working.
  @protected
  Future<void> submit(
    Emitter<SubmitState<T>> emit,
    Future<T> Function() work,
  ) async {
    emit(SubmitState<T>(SubmitStatus.busy));
    try {
      emit(SubmitState.done(await work()));
    } on Object catch (error, stackTrace) {
      emit(SubmitState.failed(describe(error, stackTrace)));
    }
  }
}
