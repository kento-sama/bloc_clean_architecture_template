import 'package:get_it/get_it.dart';

import 'data/datasources/note_remote_data_source.dart';
import 'data/repositories/note_repository_impl.dart';
import 'domain/repositories/note_repository.dart';
import 'domain/usecases/note_use_cases.dart';
import 'presentation/bloc/note_form_bloc.dart';
import 'presentation/bloc/notes_bloc.dart';

void registerNotes(GetIt di) {
  di
    ..registerLazySingleton<NoteRepository>(
      () => NoteRepositoryImpl(NoteRemoteDataSource(di())),
    )
    ..registerFactory(() => NotesBloc(GetNotes(di())))
    ..registerFactory(
      () =>
          NoteFormBloc(saveNote: SaveNote(di()), deleteNote: DeleteNote(di())),
    );
}
