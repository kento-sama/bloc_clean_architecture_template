import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_app/core/bloc/load_state.dart';
import 'package:starter_app/core/bloc/submit_state.dart';
import 'package:starter_app/core/error/app_failure.dart';

const _offline = AppFailure.offline();

/// The event is the work itself, so each test decides what happens.
class _Load extends LoadBloc<Future<int> Function(), int> {
  _Load() {
    on<Future<int> Function()>(
      (work, emit) => load(emit, work),
      transformer: restartable(),
    );
  }
}

class _Submit extends SubmitBloc<Future<int> Function(), int> {
  _Submit() {
    on<Future<int> Function()>(
      (work, emit) => submit(emit, work),
      transformer: droppable(),
    );
  }
}

/// How every list and every form behaves.
void main() {
  group('loading', () {
    blocTest<_Load, LoadState<int>>(
      'keeps the old data while it loads again and when that fails',
      build: _Load.new,
      act: (bloc) =>
          bloc
            ..reload(() async => 1)
                .then((_) => bloc.add(() async => throw _offline)),
      expect: () => [
        const LoadState<int>.loading(),
        const LoadState(data: 1),
        const LoadState(data: 1, isLoading: true),
        LoadState(data: 1, error: _offline.message),
      ],
    );

    blocTest<_Load, LoadState<int>>(
      'can be tried again after a failure',
      build: _Load.new,
      seed: () => LoadState(error: _offline.message),
      act: (bloc) => bloc.add(() async => 2),
      expect: () => const [LoadState<int>.loading(), LoadState(data: 2)],
    );

    test('an older answer never replaces a newer one', () async {
      final bloc = _Load();
      final old = Completer<int>();
      bloc.add(() => old.future);
      await pumpEventQueue();
      await bloc.reload(() async => 2);
      old.complete(1);
      await pumpEventQueue();
      expect(bloc.state, const LoadState(data: 2));
      await bloc.close();
    });
  });

  group('submitting', () {
    blocTest<_Submit, SubmitState<int>>(
      'ignores a second tap while the first one is working',
      build: _Submit.new,
      act: (bloc) => bloc
        ..add(() => Future.delayed(const Duration(milliseconds: 20), () => 1))
        ..add(() async => 2),
      wait: const Duration(milliseconds: 60),
      expect: () => const [
        SubmitState<int>(SubmitStatus.busy),
        SubmitState.done(1),
      ],
    );

    blocTest<_Submit, SubmitState<int>>(
      'shows the first message of a field',
      build: _Submit.new,
      act: (bloc) => bloc.add(
        () async => throw const AppFailure(
          'validation_failed',
          'Check the fields.',
          fields: {
            'name': ['Too long.'],
          },
        ),
      ),
      expect: () => const [
        SubmitState<int>(SubmitStatus.busy),
        SubmitState<int>.failed('Too long.'),
      ],
      errors: () => isEmpty,
    );

    blocTest<_Submit, SubmitState<int>>(
      'reports an error that nobody expected',
      build: _Submit.new,
      act: (bloc) => bloc.add(() async => throw const FormatException('Oops')),
      expect: () => const [
        SubmitState<int>(SubmitStatus.busy),
        SubmitState<int>.failed('Something went wrong. Please try again.'),
      ],
      errors: () => [isFormatException],
    );
  });
}
