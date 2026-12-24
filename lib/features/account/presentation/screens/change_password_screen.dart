import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/forms.dart';
import '../bloc/credentials_bloc.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<CredentialsBloc>(),
    child: const _PasswordForm(),
  );
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm();

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CredentialsBloc>().add(
      PasswordChanged(
        current: _current.text,
        password: _password.text,
        confirmation: _confirmation.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Change password')),
    body: BlocConsumer<CredentialsBloc, SubmitState<void>>(
      listener: (context, state) {
        if (!state.isDone) return;
        showMessage(context, 'Your password was changed.');
        Navigator.pop(context);
      },
      builder: (context, state) => FormPage(
        formKey: _form,
        footer: [
          ErrorText(state.error),
          SubmitButton(
            label: 'Change password',
            busy: state.isBusy,
            onPressed: _save,
          ),
        ],
        children: [
          const Text('This signs you out on all other devices.'),
          PasswordField(controller: _current, label: 'Current password'),
          PasswordField(
            controller: _password,
            label: 'New password',
            isNew: true,
          ),
          PasswordField(
            controller: _confirmation,
            label: 'Repeat new password',
            isNew: true,
            validator: (value) =>
                value == _password.text ? null : 'The passwords differ.',
          ),
        ],
      ),
    ),
  );
}
