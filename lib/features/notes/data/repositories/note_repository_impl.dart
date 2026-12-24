import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_remote_data_source.dart';

class NoteRepositoryImpl implements NoteRepository {
  const NoteRepositoryImpl(this._remote);

  final NoteRemoteDataSource _remote;

  @override
  Future<List<Note>> notes() => _remote.notes();

  @override
  Future<void> save({
    required String? id,
    required String title,
    required String? body,
  }) {
    final data = {'title': title, 'body': body};
    return id == null ? _remote.create(data) : _remote.update(id, data);
  }

  @override
  Future<void> delete(String id) => _remote.delete(id);
}
