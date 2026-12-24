import '../entities/note.dart';
import '../repositories/note_repository.dart';

class GetNotes {
  const GetNotes(this._notes);

  final NoteRepository _notes;

  Future<List<Note>> call() => _notes.notes();
}

class SaveNote {
  const SaveNote(this._notes);

  final NoteRepository _notes;

  /// A null [id] creates a note.
  Future<void> call({
    required String? id,
    required String title,
    required String? body,
  }) => _notes.save(id: id, title: title, body: body);
}

class DeleteNote {
  const DeleteNote(this._notes);

  final NoteRepository _notes;

  Future<void> call(String id) => _notes.delete(id);
}
