import '../entities/note.dart';

/// The server decides whose notes a person gets.
abstract interface class NoteRepository {
  Future<List<Note>> notes();

  /// A null [id] creates a note.
  Future<void> save({
    required String? id,
    required String title,
    required String? body,
  });

  Future<void> delete(String id);
}
