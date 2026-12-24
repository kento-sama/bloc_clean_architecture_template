import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/forms.dart';
import '../../domain/entities/note.dart';
import '../bloc/note_form_bloc.dart';

/// Adds, changes or deletes a note.
class NoteFormScreen extends StatelessWidget {
  const NoteFormScreen({super.key, required this.note});

  /// Null for a new note.
  final Note? note;

  /// True when something was saved, so the list has to load again.
  static Future<bool> open(BuildContext context, Note? note) async =>
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => NoteFormScreen(note: note)),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<NoteFormBloc>(),
    child: _NoteForm(note: note),
  );
}

class _NoteForm extends StatefulWidget {
  const _NoteForm({required this.note});

  final Note? note;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.note?.title);
  late final _body = TextEditingController(text: widget.note?.body);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<NoteFormBloc>().add(
      NoteSaved(
        id: widget.note?.id,
        title: _title.text.trim(),
        body: optionalText(_body),
      ),
    );
  }

  Future<void> _delete() async {
    final note = widget.note!;
    final confirmed = await confirm(
      context,
      title: 'Delete this note?',
      message: note.title,
      action: 'Delete',
    );
    if (confirmed && mounted) {
      context.read<NoteFormBloc>().add(NoteDeleted(note.id));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.note == null ? 'New note' : 'Edit note')),
    body: BlocConsumer<NoteFormBloc, SubmitState<void>>(
      listener: (context, state) {
        if (state.isDone) Navigator.pop(context, true);
      },
      builder: (context, state) => FormPage(
        formKey: _form,
        footer: [
          ErrorText(state.error),
          SubmitButton(label: 'Save', busy: state.isBusy, onPressed: _save),
        ],
        children: [
          TextFormField(
            key: const Key('note-title'),
            controller: _title,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: notEmpty,
          ),
          TextFormField(
            controller: _body,
            minLines: 4,
            maxLines: 10,
            maxLength: 5000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Text (optional)'),
          ),
          if (widget.note != null)
            TextButton(
              onPressed: state.isBusy ? null : _delete,
              child: const Text('Delete note'),
            ),
        ],
      ),
    ),
  );
}
