import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'describe_error.dart';

/// Something that comes from the server. While it is loaded again, and when
/// that fails, the old [data] stays.
class LoadState<T> extends Equatable {
  const LoadState({this.data, this.error, this.isLoading = false});

  const LoadState.loading() : this(isLoading: true);

  final T? data;

  /// Why the last attempt failed, as text for the person.
  final String? error;
  final bool isLoading;

  @override
  List<Object?> get props => [data, error, isLoading];
}

/// A bloc that loads one thing. It starts with a spinner.
abstract class LoadBloc<E, T> extends Bloc<E, LoadState<T>>
    with DescribesErrors {
  // Without const, which would forget the T and make equal states differ.
  LoadBloc() : super(LoadState<T>.loading());

  /// Register the event with `restartable()`, so an older answer never
  /// replaces a newer one.
  @protected
  Future<void> load(
    Emitter<LoadState<T>> emit,
    Future<T> Function() work,
  ) async {
    emit(LoadState(data: state.data, isLoading: true));
    try {
      emit(LoadState(data: await work()));
    } on Object catch (error, stackTrace) {
      emit(LoadState(data: state.data, error: describe(error, stackTrace)));
    }
  }

  /// Adds [event] and waits until the answer is there, for a RefreshIndicator.
  Future<void> reload(E event) async {
    final done = stream.firstWhere(
      (state) => !state.isLoading,
      orElse: () => state,
    );
    add(event);
    await done;
  }
}
