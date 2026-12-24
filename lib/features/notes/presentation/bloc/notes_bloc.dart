import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/note_use_cases.dart';

sealed class NotesEvent {
  const NotesEvent();
}

class NotesRequested extends NotesEvent {
  const NotesRequested();
}

class NotesBloc extends LoadBloc<NotesEvent, List<Note>> {
  NotesBloc(GetNotes getNotes) {
    on<NotesRequested>(
      (event, emit) => load(emit, getNotes.call),
      transformer: restartable(),
    );
  }
}
