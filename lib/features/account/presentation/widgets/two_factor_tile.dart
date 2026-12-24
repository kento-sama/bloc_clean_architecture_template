import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/forms.dart';
import '../../../../core/widgets/load_view.dart';
import '../../domain/entities/account.dart';
import '../bloc/security_bloc.dart';
import '../bloc/two_factor_bloc.dart';

/// Shows whether two-factor sign-in is on. A tap turns it on or off.
class TwoFactorTile extends StatelessWidget {
  const TwoFactorTile({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => di<SecurityBloc>()..add(const SecurityRequested()),
      ),
      BlocProvider(create: (_) => di<EnableTwoFactorBloc>()),
    ],
    child: BlocListener<EnableTwoFactorBloc, SubmitState<String?>>(
      listener: _afterEnabling,
      child: BlocConsumer<SecurityBloc, LoadState<AccountSecurity>>(
        listener: showLoadError,
        builder: (context, state) => ListTile(
          leading: const Icon(Icons.security),
          title: const Text('Two-factor sign-in'),
          subtitle: Text(switch (state) {
            LoadState(:final data?) => switch (data.twoFactorMethod) {
              'email' => 'On, with codes by email',
              'authenticator' => 'On, with an authenticator app',
              _ => 'Off',
            },
            LoadState(error: _?) => 'Not available. Check the connection.',
            _ => 'Loading…',
          }),
          onTap: () => switch (state.data) {
            null => context.read<SecurityBloc>().add(const SecurityRequested()),
            AccountSecurity(twoFactorMethod: null) => _enable(context),
            _ => _disable(context),
          },
        ),
      ),
    ),
  );

  Future<void> _disable(BuildContext context) async {
    final password = await askText(
      context,
      title: 'Turn off two-factor sign-in',
      label: 'Password',
      action: 'Turn off',
      obscure: true,
    );
    if (password != null && context.mounted) {
      context.read<SecurityBloc>().add(TwoFactorDisabled(password));
    }
  }

  Future<void> _enable(BuildContext context) async {
    final method = await showDialog<String>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: const Text('How do you want to get codes?'),
        children: [
          for (final (value, label) in const [
            ('authenticator', 'Authenticator app'),
            ('email', 'Email'),
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialog, value),
              child: Text(label),
            ),
        ],
      ),
    );
    if (method == null || !context.mounted) return;
    final password = await askText(
      context,
      title: 'Confirm it is you',
      label: 'Password',
      action: 'Continue',
      obscure: true,
    );
    if (password == null || !context.mounted) return;
    context.read<EnableTwoFactorBloc>().add(
      TwoFactorEnabled(method: method, password: password),
    );
  }

  Future<void> _afterEnabling(
    BuildContext context,
    SubmitState<String?> state,
  ) async {
    if (state.error case final error?) showMessage(context, error);
    if (!state.isDone) return;
    if (state.result case final secret?) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => BlocProvider(
          create: (_) => di<ConfirmTwoFactorBloc>(),
          child: _AuthenticatorDialog(secret: secret),
        ),
      );
    }
    if (context.mounted) {
      context.read<SecurityBloc>().add(const SecurityRequested());
    }
  }
}

/// First the secret and a code to confirm it, then the recovery codes.
class _AuthenticatorDialog extends StatefulWidget {
  const _AuthenticatorDialog({required this.secret});

  final String secret;

  @override
  State<_AuthenticatorDialog> createState() => _AuthenticatorDialogState();
}

class _AuthenticatorDialogState extends State<_AuthenticatorDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _confirm() => context.read<ConfirmTwoFactorBloc>().add(
    TwoFactorConfirmed(_code.text.trim()),
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ConfirmTwoFactorBloc>().state;
    final codes = state.result;
    final text = codes?.join('\n') ?? widget.secret;
    return AlertDialog(
      scrollable: true,
      title: Text(codes == null ? 'Authenticator app' : 'Recovery codes'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            codes == null
                ? 'Add this key to your authenticator app, then enter the code '
                      'that it shows.'
                : 'Keep these codes in a safe place. Each one works once when '
                      'you lose your phone. They are not shown again.',
          ),
          SelectableText(text, style: const TextStyle(fontFamily: 'monospace')),
          TextButton.icon(
            onPressed: () => Clipboard.setData(ClipboardData(text: text)),
            icon: const Icon(Icons.copy),
            label: const Text('Copy'),
          ),
          if (codes == null)
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(labelText: 'Code'),
            ),
          ErrorText(state.error),
        ],
      ),
      actions: [
        if (codes == null)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        FilledButton(
          onPressed: state.isBusy
              ? null
              : codes == null
              ? _confirm
              : () => Navigator.pop(context),
          child: Text(codes == null ? 'Confirm' : 'I saved them'),
        ),
      ],
    );
  }
}
