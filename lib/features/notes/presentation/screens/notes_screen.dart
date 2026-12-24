import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/access/permissions.dart';
import '../../../../core/di.dart';
import '../../../../core/format.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../auth/presentation/bloc/session_context.dart';
import '../../../auth/presentation/widgets/rights_listener.dart';
import '../../domain/entities/note.dart';
import '../bloc/notes_bloc.dart';
import 'note_form_screen.dart';

/// The example feature: a list and a form behind a permission.
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<NotesBloc>()..add(const NotesRequested()),
    child: const _NotesView(),
  );
}

class _NotesView extends StatelessWidget {
  const _NotesView();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<NotesBloc>();
    final seesOthers = context.watchAccess().can(Permissions.notesManage);
    return RightsListener(
      // Other rights mean another list.
      onChanged: () => bloc.add(const NotesRequested()),
      child: Scaffold(
        appBar: AppBar(title: Text(seesOthers ? 'Notes' : 'My notes')),
        // No Guard here: the route already needs the same permission.
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _open(context, null),
          icon: const Icon(Icons.add),
          label: const Text('Add note'),
        ),
        body: LoadView(
          bloc: bloc,
          reload: const NotesRequested(),
          builder: (notes) => notes.isEmpty
              ? const EmptyView(
                  icon: Icons.sticky_note_2,
                  message: 'There are no notes yet.',
                )
              : RefreshIndicator(
                  onRefresh: () => bloc.reload(const NotesRequested()),
                  child: PageWidth(
                    bottom: 88,
                    builder: (padding) => ListView.builder(
                      padding: padding,
                      itemCount: notes.length,
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return ListTile(
                          title: Text(note.title),
                          subtitle: Text(
                            [
                              if (seesOthers) note.author,
                              formatDateTime(note.createdAt),
                            ].join(' · '),
                          ),
                          onTap: () => _open(context, note),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, Note? note) async {
    final saved = await NoteFormScreen.open(context, note);
    if (saved && context.mounted) {
      context.read<NotesBloc>().add(const NotesRequested());
    }
  }
}
