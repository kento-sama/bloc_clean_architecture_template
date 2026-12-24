import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/brand/brand_logo.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di.dart';
import '../../../../core/format.dart';
import '../../../../core/widgets/forms.dart';
import '../../domain/entities/session_status.dart';
import '../../domain/entities/sign_in_result.dart';
import '../bloc/session_bloc.dart';
import '../bloc/sign_in_bloc.dart';
import '../widgets/next_sign_in_step.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => di<SignInBloc>(), child: const _LoginForm());
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    if (!_form.currentState!.validate()) return;
    context.read<SignInBloc>().add(
      PasswordSubmitted(_email.text.trim(), _password.text),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocConsumer<SignInBloc, SubmitState<SignInResult>>(
      listener: nextSignInStep,
      builder: (context, state) => FormPage(
        formKey: _form,
        children: [
          const BrandLockup(),
          Text(
            'Sign in',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          TextFormField(
            key: const Key('email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            autofillHints: const [AutofillHints.username],
            decoration: const InputDecoration(labelText: 'Email'),
            validator: validEmail,
          ),
          PasswordField(
            key: const Key('password'),
            controller: _password,
            onSubmitted: _signIn,
          ),
          ErrorText(state.isIdle ? _whySignedOut(context) : state.error),
          SubmitButton(
            label: 'Sign in',
            busy: state.isBusy,
            onPressed: _signIn,
          ),
          if (AppConfig.pinSignIn)
            OutlinedButton.icon(
              onPressed: () => context.go('/pin'),
              icon: const Icon(Icons.dialpad),
              label: const Text('Use a PIN'),
            ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                onPressed: () => context.go('/register'),
                child: const Text('Create an organization'),
              ),
              TextButton(
                onPressed: () => context.go('/join'),
                child: const Text('Join an organization'),
              ),
              TextButton(
                onPressed: () => context.go('/forgot'),
                child: const Text('Forgot password'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Null unless the last session ended without the person signing out.
String? _whySignedOut(BuildContext context) =>
    switch (context.watch<SessionBloc>().state) {
      SessionNone(reason: EndedByServer()) =>
        'Your session has ended. Please sign in again.',
      SessionNone(reason: final EndedByDeletion deletion) =>
        deletion.deletesOrganization
            ? 'Your account and your organization will be deleted on '
                  '${formatDate(deletion.dueAt)}. '
                  'Sign in before that day to keep them.'
            : 'Your account will be deleted on ${formatDate(deletion.dueAt)}. '
                  'Sign in before that day to keep it.',
      _ => null,
    };
