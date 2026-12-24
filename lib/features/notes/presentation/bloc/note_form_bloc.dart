import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/usecases/note_use_cases.dart';

sealed class NoteFormEvent {
  const NoteFormEvent();
}

class NoteSaved extends NoteFormEvent {
  const NoteSaved({required this.id, required this.title, required this.body});

  /// Null for a new note.
  final String? id;
  final String title;
  final String? body;
}

class NoteDeleted extends NoteFormEvent {
  const NoteDeleted(this.id);

  final String id;
}

class NoteFormBloc extends SubmitBloc<NoteFormEvent, void> {
  NoteFormBloc({required SaveNote saveNote, required DeleteNote deleteNote}) {
    on<NoteFormEvent>(
      (event, emit) => submit(
        emit,
        () => switch (event) {
          NoteSaved(:final id, :final title, :final body) => saveNote(
            id: id,
            title: title,
            body: body,
          ),
          NoteDeleted(:final id) => deleteNote(id),
        },
      ),
      transformer: droppable(),
    );
  }
}
