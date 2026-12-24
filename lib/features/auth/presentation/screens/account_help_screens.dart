import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/forms.dart';
import '../bloc/email_bloc.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<EmailBloc>(),
    child: Scaffold(
      appBar: AppBar(title: const Text('Confirm your email')),
      body: BlocConsumer<EmailBloc, SubmitState<void>>(
        listener: (context, state) {
          if (state.isDone) showMessage(context, 'The email was sent again.');
        },
        builder: (context, state) => FormPage(
          children: [
            const Icon(Icons.mark_email_unread, size: 56),
            Text(
              'Open the link that was sent to $email. Then sign in.',
              textAlign: TextAlign.center,
            ),
            ErrorText(state.error),
            FilledButton(
              onPressed: () => context.go('/login'),
              child: const Text('Go to sign in'),
            ),
            TextButton(
              onPressed: state.isBusy
                  ? null
                  : () => context.read<EmailBloc>().add(
                      VerificationRequested(email),
                    ),
              child: const Text('Send the email again'),
            ),
          ],
        ),
      ),
    ),
  );
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<EmailBloc>(),
    child: const _ForgotPasswordForm(),
  );
}

class _ForgotPasswordForm extends StatefulWidget {
  const _ForgotPasswordForm();

  @override
  State<_ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<_ForgotPasswordForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (!_form.currentState!.validate()) return;
    context.read<EmailBloc>().add(PasswordResetRequested(_email.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EmailBloc>().state;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go('/login')),
        title: const Text('Forgot password'),
      ),
      body: FormPage(
        formKey: _form,
        children: state.isDone
            ? [
                const Text(
                  'If this address has an account, an email with a reset link '
                  'is on its way.',
                ),
              ]
            : [
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: validEmail,
                ),
                ErrorText(state.error),
                SubmitButton(
                  label: 'Send reset link',
                  busy: state.isBusy,
                  onPressed: _send,
                ),
              ],
      ),
    );
  }
}
