import '../../domain/entities/note.dart';

class NoteModel extends Note {
  NoteModel.fromJson(Map<String, dynamic> json)
    : super(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String?,
        authorId: json['user_id'] as String,
        author: json['author'] as String,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );
}
