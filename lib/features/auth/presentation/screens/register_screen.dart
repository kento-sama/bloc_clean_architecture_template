import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/forms.dart';
import '../../domain/entities/new_account.dart';
import '../bloc/sign_up_bloc.dart';
import '../widgets/next_sign_in_step.dart';

/// Creates an organization, or an account for one that has added this email.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key, required this.joinsOrganization});

  final bool joinsOrganization;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<SignUpBloc>(),
    child: _RegisterForm(joinsOrganization: joinsOrganization),
  );
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm({required this.joinsOrganization});

  final bool joinsOrganization;

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _form = GlobalKey<FormState>();
  final _organization = TextEditingController();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _organization,
      _firstName,
      _lastName,
      _email,
      _password,
      _confirmation,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _register() {
    if (!_form.currentState!.validate()) return;
    final account = NewAccount(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      passwordConfirmation: _confirmation.text,
    );
    context.read<SignUpBloc>().add(
      widget.joinsOrganization
          ? OrganizationJoined(account)
          : OrganizationCreated(account, _organization.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(onPressed: () => context.go('/login')),
      title: Text(
        widget.joinsOrganization
            ? 'Join an organization'
            : 'Create an organization',
      ),
    ),
    body: BlocConsumer<SignUpBloc, SubmitState<void>>(
      listener: (context, state) {
        if (state.isDone) context.go(verifyPath(_email.text.trim()));
      },
      builder: (context, state) => FormPage(
        formKey: _form,
        children: [
          if (widget.joinsOrganization)
            const Text('Use the email address that the owner added.')
          else
            TextFormField(
              controller: _organization,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Name of the organization',
              ),
              validator: notEmpty,
            ),
          TextFormField(
            controller: _firstName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'First name'),
            validator: notEmpty,
          ),
          TextFormField(
            controller: _lastName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Last name'),
            validator: notEmpty,
          ),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: validEmail,
          ),
          PasswordField(controller: _password, isNew: true),
          PasswordField(
            controller: _confirmation,
            label: 'Repeat password',
            isNew: true,
            validator: (value) =>
                value == _password.text ? null : 'The passwords differ.',
          ),
          ErrorText(state.error),
          SubmitButton(
            label: 'Create account',
            busy: state.isBusy,
            onPressed: _register,
          ),
        ],
      ),
    ),
  );
}
