import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/access/permissions.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../auth/presentation/widgets/guard.dart';
import '../../domain/entities/role.dart';
import '../bloc/roles_bloc.dart';
import 'role_form_screen.dart';

class RolesScreen extends StatelessWidget {
  const RolesScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<RolesBloc>()..add(const RolesRequested()),
    child: const _RolesView(),
  );
}

class _RolesView extends StatelessWidget {
  const _RolesView();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Roles and permissions')),
    floatingActionButton: Guard(
      permission: Permissions.rolesManage,
      child: FloatingActionButton.extended(
        onPressed: () => _open(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Add role'),
      ),
    ),
    body: LoadView(
      bloc: context.read<RolesBloc>(),
      reload: const RolesRequested(),
      builder: (roles) => PageWidth(
        bottom: 88,
        builder: (padding) => ListView(
          padding: padding,
          children: [
            for (final role in roles)
              ListTile(
                leading: const Icon(Icons.badge),
                title: Text(role.name),
                subtitle: Text(
                  role.isSuperAdmin
                      ? 'Every permission, also new ones'
                      : '${role.permissions.length} permissions',
                ),
                onTap: () => _open(context, role),
              ),
          ],
        ),
      ),
    ),
  );

  Future<void> _open(BuildContext context, Role? role) async {
    final saved = await RoleFormScreen.open(context, role);
    if (saved && context.mounted) {
      context.read<RolesBloc>().add(const RolesRequested());
    }
  }
}
