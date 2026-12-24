import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/widgets/feedback.dart';
import '../core/widgets/layout.dart';
import '../features/auth/presentation/bloc/session_bloc.dart';
import '../features/auth/presentation/bloc/session_context.dart';
import 'route_access.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const _groups = [
    (
      'Organization',
      [
        ('/more/members', 'Members', Icons.people),
        ('/more/roles', 'Roles and permissions', Icons.admin_panel_settings),
        ('/more/organization', 'Organization', Icons.business),
        // make_feature adds entries here.
      ],
    ),
    ('You', [('/more/account', 'My account', Icons.person)]),
  ];

  @override
  Widget build(BuildContext context) {
    final session = context.watchSession();
    return Scaffold(
      appBar: AppBar(title: Text(session.organization.name)),
      body: PageWidth(
        maxWidth: 640,
        gutter: 12,
        builder: (padding) => SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(session.user.name),
                subtitle: Text(session.user.roles.join(', ')),
              ),
              for (final (title, entries) in _groups)
                _Group(title, [
                  for (final (path, label, icon) in entries)
                    if (canOpen(path, session.access))
                      ListTile(
                        leading: Icon(icon),
                        title: Text(label),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go(path),
                      ),
                ]),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
                onPressed: () => _signOut(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await confirm(
      context,
      title: 'Sign out?',
      message: AppConfig.pinSignIn
          ? 'You need your password or PIN to sign in again.'
          : 'You need your password to sign in again.',
      action: 'Sign out',
    );
    if (confirmed && context.mounted) {
      context.read<SessionBloc>().add(const SignOutRequested());
    }
  }
}

/// A heading with its entries. Nothing when this person may open none of them.
class _Group extends StatelessWidget {
  const _Group(this.title, this.entries);

  final String title;
  final List<Widget> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(children: entries),
        ),
      ],
    );
  }
}
