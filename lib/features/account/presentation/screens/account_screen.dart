import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../auth/presentation/bloc/session_context.dart';
import '../bloc/credentials_bloc.dart';
import '../widgets/account_sessions.dart';
import '../widgets/two_factor_tile.dart';
import 'change_password_screen.dart';
import 'delete_account_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watchSession();
    return Scaffold(
      appBar: AppBar(title: const Text('My account')),
      body: session.isPinSession
          ? const EmptyView(
              icon: Icons.lock,
              message:
                  'You are signed in with a PIN. Sign in with your password to '
                  'change or delete your account.',
            )
          : PageWidth(
              builder: (padding) => ListView(
                padding: padding,
                children: [
                  ListTile(
                    leading: const Icon(Icons.email),
                    title: Text(session.user.email ?? session.user.name),
                  ),
                  if (AppConfig.pinSignIn) const _PinTile(),
                  ListTile(
                    leading: const Icon(Icons.password),
                    title: const Text('Change password'),
                    onTap: () => _open(context, const ChangePasswordScreen()),
                  ),
                  const Divider(),
                  const TwoFactorTile(),
                  const Divider(),
                  const AccountSessions(),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.delete_forever),
                    title: const Text('Delete my account'),
                    textColor: Theme.of(context).colorScheme.error,
                    iconColor: Theme.of(context).colorScheme.error,
                    onTap: () => _open(context, const DeleteAccountScreen()),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => screen));
}

class _PinTile extends StatelessWidget {
  const _PinTile();

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<CredentialsBloc>(),
    child: BlocConsumer<CredentialsBloc, SubmitState<void>>(
      listener: (context, state) {
        if (state.isDone) showMessage(context, 'Your PIN was saved.');
        if (state.error case final error?) showMessage(context, error);
      },
      builder: (context, state) => ListTile(
        leading: const Icon(Icons.dialpad),
        title: const Text('Set my PIN'),
        subtitle: const Text('For quick sign-in on this device'),
        onTap: () => _setPin(context),
      ),
    ),
  );

  Future<void> _setPin(BuildContext context) async {
    final pin = await askText(
      context,
      title: 'Set my PIN',
      label: '4 to 6 digits',
      action: 'Save',
      obscure: true,
      digitsOnly: true,
      maxLength: 6,
    );
    if (pin != null && context.mounted) {
      context.read<CredentialsBloc>().add(PinChanged(pin));
    }
  }
}
