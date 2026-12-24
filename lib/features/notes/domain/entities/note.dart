import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.authorId,
    required this.author,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String? body;
  final String authorId;
  final String author;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, title, body, authorId, author, createdAt];
}
