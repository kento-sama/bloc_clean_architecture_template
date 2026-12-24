import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di.dart';
import '../../../../core/format.dart';
import '../../../../core/widgets/load_view.dart';
import '../bloc/account_sessions_bloc.dart';

/// Where the person is signed in, with buttons to end it.
class AccountSessions extends StatelessWidget {
  const AccountSessions({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        di<AccountSessionsBloc>()..add(const AccountSessionsRequested()),
    child: const _SessionList(),
  );
}

class _SessionList extends StatelessWidget {
  const _SessionList();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountSessionsBloc>();
    return Column(
      children: [
        ListTile(
          title: const Text('Where you are signed in'),
          trailing: TextButton(
            onPressed: () => bloc.add(const OtherDevicesSignedOut()),
            child: const Text('Sign out others'),
          ),
        ),
        LoadView(
          bloc: bloc,
          reload: const AccountSessionsRequested(),
          builder: (rows) => Column(
            children: [
              for (final row in rows)
                ListTile(
                  leading: const Icon(Icons.devices),
                  title: Text(row.isCurrent ? 'This device' : row.description),
                  subtitle: row.lastUsedAt == null
                      ? null
                      : Text('Last used ${formatDateTime(row.lastUsedAt!)}'),
                  trailing: row.isCurrent
                      ? null
                      : IconButton(
                          tooltip: 'Sign out this device',
                          icon: const Icon(Icons.logout),
                          onPressed: () => bloc.add(DeviceSignedOut(row.id)),
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
