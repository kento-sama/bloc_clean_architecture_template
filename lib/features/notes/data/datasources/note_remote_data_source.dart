import '../../../../core/network/api_client.dart';
import '../models/note_model.dart';

class NoteRemoteDataSource {
  const NoteRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<NoteModel>> notes() async => [
    for (final json in await _api.getAllPages('/notes'))
      NoteModel.fromJson(json),
  ];

  Future<void> create(Map<String, Object?> data) =>
      _api.post('/notes', data: data);

  Future<void> update(String id, Map<String, Object?> data) =>
      _api.patch('/notes/$id', data: data);

  Future<void> delete(String id) => _api.delete('/notes/$id');
}
