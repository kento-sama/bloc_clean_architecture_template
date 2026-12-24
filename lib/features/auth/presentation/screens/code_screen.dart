import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/forms.dart';
import '../../domain/entities/sign_in_result.dart';
import '../bloc/sign_in_bloc.dart';
import '../widgets/next_sign_in_step.dart';

class CodeScreen extends StatelessWidget {
  const CodeScreen({
    super.key,
    required this.challengeId,
    required this.byEmail,
  });

  final String challengeId;
  final bool byEmail;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<SignInBloc>(),
    child: _CodeForm(challengeId: challengeId, byEmail: byEmail),
  );
}

class _CodeForm extends StatefulWidget {
  const _CodeForm({required this.challengeId, required this.byEmail});

  final String challengeId;
  final bool byEmail;

  @override
  State<_CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends State<_CodeForm> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _verify() {
    if (!_form.currentState!.validate()) return;
    context.read<SignInBloc>().add(
      CodeSubmitted(widget.challengeId, _code.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(onPressed: () => context.go('/login')),
      title: const Text('Enter your code'),
    ),
    body: BlocConsumer<SignInBloc, SubmitState<SignInResult>>(
      listener: nextSignInStep,
      builder: (context, state) => FormPage(
        formKey: _form,
        children: [
          Text(
            widget.byEmail
                ? 'A code was sent to your email address.'
                : 'Enter the code from your authenticator app, or one of your '
                      'recovery codes.',
          ),
          TextFormField(
            controller: _code,
            autofocus: true,
            autofillHints: const [AutofillHints.oneTimeCode],
            decoration: const InputDecoration(labelText: 'Code'),
            validator: notEmpty,
            onFieldSubmitted: (_) => _verify(),
          ),
          ErrorText(state.error),
          SubmitButton(
            label: 'Sign in',
            busy: state.isBusy,
            onPressed: _verify,
          ),
        ],
      ),
    ),
  );
}
