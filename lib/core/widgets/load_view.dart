import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/load_state.dart';
import 'feedback.dart';

/// What a bloc loaded: a spinner, the reason why it failed with a button to
/// try again, or [builder]. If loading it once more fails, the old data stays
/// and a message says why.
class LoadView<E, T> extends StatelessWidget {
  const LoadView({
    super.key,
    required this.bloc,
    required this.reload,
    required this.builder,
  });

  final LoadBloc<E, T> bloc;

  /// The event that loads it again.
  final E reload;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<LoadBloc<E, T>, LoadState<T>>(
        bloc: bloc,
        listener: showLoadError,
        builder: (context, state) => LoadStateView(
          state: state,
          onRetry: () => bloc.add(reload),
          builder: builder,
        ),
      );
}

/// The same for a [LoadState] that is only a part of the state of a bloc.
class LoadStateView<T> extends StatelessWidget {
  const LoadStateView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.builder,
  });

  final LoadState<T> state;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => switch (state) {
    LoadState(:final data?) => builder(data),
    LoadState(:final error?) => EmptyView(
      icon: Icons.error_outline,
      message: error,
      action: FilledButton(onPressed: onRetry, child: const Text('Try again')),
    ),
    _ => const Center(child: CircularProgressIndicator()),
  };
}

/// For a listener: tells why old data could not be replaced.
void showLoadError(BuildContext context, LoadState<Object?> state) {
  if (state case LoadState(data: _?, :final error?)) {
    showMessage(context, error);
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (action case final action?) ...[
            const SizedBox(height: 16),
            action,
          ],
        ],
      ),
    ),
  );
}
