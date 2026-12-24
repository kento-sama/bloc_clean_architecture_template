import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/access/permissions.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../auth/presentation/bloc/session_context.dart';
import '../../../auth/presentation/widgets/guard.dart';
import '../../domain/entities/member.dart';
import '../bloc/members_bloc.dart';
import 'member_form_screen.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<MembersBloc>()..add(const MembersRequested()),
    child: const _MembersView(),
  );
}

class _MembersView extends StatelessWidget {
  const _MembersView();

  @override
  Widget build(BuildContext context) {
    final canManage = context.watchAccess().can(Permissions.membersManage);
    return Scaffold(
      appBar: AppBar(title: const Text('Members')),
      floatingActionButton: Guard(
        permission: Permissions.membersManage,
        child: FloatingActionButton.extended(
          onPressed: () => _edit(context, null),
          icon: const Icon(Icons.person_add),
          label: const Text('Add member'),
        ),
      ),
      body: LoadView(
        bloc: context.read<MembersBloc>(),
        reload: const MembersRequested(),
        builder: (members) => PageWidth(
          bottom: 88,
          builder: (padding) => ListView(
            padding: padding,
            children: [
              for (final member in members)
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(member.name),
                  subtitle: Text(
                    [
                      member.roleName ?? 'No role',
                      if (member.hasPin) 'PIN',
                      if (member.email != null && !member.hasAccount)
                        'Invited, has not joined yet',
                      if (!member.isActive) 'Access is off',
                    ].join(' · '),
                  ),
                  onTap: canManage ? () => _edit(context, member) : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, Member? member) async {
    final saved = await MemberFormScreen.open(context, member);
    if (saved && context.mounted) {
      context.read<MembersBloc>().add(const MembersRequested());
    }
  }
}
