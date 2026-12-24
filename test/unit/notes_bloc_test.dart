import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:starter_app/core/bloc/load_state.dart';
import 'package:starter_app/core/bloc/submit_state.dart';
import 'package:starter_app/core/error/app_failure.dart';
import 'package:starter_app/features/notes/domain/entities/note.dart';
import 'package:starter_app/features/notes/domain/repositories/note_repository.dart';
import 'package:starter_app/features/notes/domain/usecases/note_use_cases.dart';
import 'package:starter_app/features/notes/presentation/bloc/note_form_bloc.dart';
import 'package:starter_app/features/notes/presentation/bloc/notes_bloc.dart';

class _Notes extends Mock implements NoteRepository {}

/// Tests of the blocs of the example feature, without a screen or a server.
void main() {
  final note = Note(
    id: 'note-1',
    title: 'Call the supplier',
    body: null,
    authorId: 'user-1',
    author: 'Ana',
    createdAt: DateTime(2026, 12, 22),
  );
  late _Notes notes;
  setUp(() => notes = _Notes());

  blocTest<NotesBloc, LoadState<List<Note>>>(
    'the list is loaded',
    setUp: () => when(() => notes.notes()).thenAnswer((_) async => [note]),
    build: () => NotesBloc(GetNotes(notes)),
    act: (bloc) => bloc.add(const NotesRequested()),
    expect: () => [
      const LoadState<List<Note>>.loading(),
      LoadState(data: [note]),
    ],
  );

  blocTest<NoteFormBloc, SubmitState<void>>(
    'a note is saved',
    setUp: () =>
        when(() => notes.save(id: null, title: 'New', body: null))
            .thenAnswer((_) async {}),
    build: () =>
        NoteFormBloc(saveNote: SaveNote(notes), deleteNote: DeleteNote(notes)),
    act: (bloc) =>
        bloc.add(const NoteSaved(id: null, title: 'New', body: null)),
    expect: () => const [
      SubmitState<void>(SubmitStatus.busy),
      SubmitState<void>.done(),
    ],
  );

  blocTest<NoteFormBloc, SubmitState<void>>(
    'a refusal is shown',
    setUp: () =>
        when(() => notes.delete('note-1'))
            .thenThrow(const AppFailure('forbidden', 'You may not do this.')),
    build: () =>
        NoteFormBloc(saveNote: SaveNote(notes), deleteNote: DeleteNote(notes)),
    act: (bloc) => bloc.add(const NoteDeleted('note-1')),
    expect: () => const [
      SubmitState<void>(SubmitStatus.busy),
      SubmitState<void>.failed('You may not do this.'),
    ],
  );
}
