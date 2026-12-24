import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/forms.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../auth/presentation/bloc/session_context.dart';
import '../../domain/entities/deletion.dart';
import '../bloc/delete_account_bloc.dart';

/// Says what will be deleted, and asks for the password.
class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            di<DeletionPreviewBloc>()..add(const DeletionPreviewRequested()),
      ),
      BlocProvider(create: (_) => di<DeleteAccountBloc>()),
    ],
    child: Scaffold(
      appBar: AppBar(title: const Text('Delete my account')),
      body: Builder(
        builder: (context) => LoadView(
          bloc: context.read<DeletionPreviewBloc>(),
          reload: const DeletionPreviewRequested(),
          builder: _DeleteForm.new,
        ),
      ),
    ),
  );
}

class _DeleteForm extends StatefulWidget {
  const _DeleteForm(this.preview);

  final DeletionPreview preview;

  @override
  State<_DeleteForm> createState() => _DeleteFormState();
}

class _DeleteFormState extends State<_DeleteForm> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _understood = false;

  bool get _deletesOrganization => widget.preview.deletesOrganization;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _delete() {
    if (!_form.currentState!.validate()) return;
    context.read<DeleteAccountBloc>().add(
      DeletionConfirmed(
        password: _password.text,
        deletesOrganization: _deletesOrganization,
      ),
    );
  }

  void _afterDeleting(BuildContext context, SubmitState<DeletionResult> state) {
    // When it started, the router opens the sign-in screen.
    if (state.result case DeletionChanged(:final message)) {
      showMessage(context, message);
      // The warnings are wrong now, so the person has to read them again.
      setState(() => _understood = false);
      context.read<DeletionPreviewBloc>().add(const DeletionPreviewRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watchSession();
    final days = widget.preview.days;
    final colors = Theme.of(context).colorScheme;
    return BlocConsumer<DeleteAccountBloc, SubmitState<DeletionResult>>(
      listener: _afterDeleting,
      builder: (context, state) => FormPage(
        formKey: _form,
        footer: [
          ErrorText(state.error),
          FilledButtonTheme(
            data: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
            ),
            child: SubmitButton(
              label: 'Delete my account',
              busy: state.isBusy,
              onPressed: _understood ? _delete : null,
            ),
          ),
        ],
        children: [
          if (_deletesOrganization) ...[
            Text(
              'You are the only owner, so your whole organization is '
              'deleted too.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              'This includes everything that anybody saved in '
              '${session.organization.name}. Nobody can work in it from now on.',
            ),
            const Text(
              'Do you want it to go on? Give somebody else the role of owner '
              'under Members first.',
            ),
          ] else
            const Text(
              'Your name, email address and password are deleted. The '
              'organization stays, and so does what you made there, but without '
              'your name.',
            ),
          Text(
            'You are signed out everywhere now. The deletion follows after $days '
            'days. Until then you can sign in and keep your account. After that, '
            'nobody can bring it back.',
          ),
          PasswordField(controller: _password),
          CheckboxListTile(
            value: _understood,
            onChanged: state.isBusy
                ? null
                : (value) => setState(() => _understood = value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(
              _deletesOrganization
                  ? 'I understand that my account and the whole organization '
                        'will be deleted.'
                  : 'I understand that my account will be deleted.',
            ),
          ),
        ],
      ),
    );
  }
}
