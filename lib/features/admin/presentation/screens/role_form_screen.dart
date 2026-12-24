import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/access/permissions.dart';
import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/forms.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../auth/presentation/bloc/session_context.dart';
import '../../domain/entities/role.dart';
import '../bloc/permissions_bloc.dart';
import '../bloc/role_form_bloc.dart';
import '../widgets/permission_picker.dart';

/// Shows a role. People with the right can change or delete it.
class RoleFormScreen extends StatelessWidget {
  const RoleFormScreen({super.key, required this.role});

  /// Null for a new role.
  final Role? role;

  /// True when something was saved, so the list has to load again.
  static Future<bool> open(BuildContext context, Role? role) async =>
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => RoleFormScreen(role: role)),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => di<RoleFormBloc>()),
      BlocProvider(
        create: (_) => di<PermissionsBloc>()..add(const PermissionsRequested()),
      ),
    ],
    child: _RoleForm(role: role),
  );
}

class _RoleForm extends StatefulWidget {
  const _RoleForm({required this.role});

  final Role? role;

  @override
  State<_RoleForm> createState() => _RoleFormState();
}

class _RoleFormState extends State<_RoleForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.role?.name);
  late Set<String> _permissions = widget.role?.permissions ?? const {};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<RoleFormBloc>().add(
      RoleSaved(
        id: widget.role?.id,
        name: _name.text.trim(),
        permissions: _permissions,
      ),
    );
  }

  Future<void> _delete() async {
    final role = widget.role!;
    final confirmed = await confirm(
      context,
      title: 'Delete ${role.name}?',
      message: 'This only works when nobody has the role.',
      action: 'Delete',
    );
    if (confirmed && mounted) {
      context.read<RoleFormBloc>().add(RoleDeleted(role.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.role;
    final canEdit =
        context.watchAccess().can(Permissions.rolesManage) &&
        !(role?.isProtected ?? false);
    return Scaffold(
      appBar: AppBar(title: Text(role?.name ?? 'New role')),
      body: BlocConsumer<RoleFormBloc, SubmitState<void>>(
        listener: (context, state) {
          if (state.isDone) Navigator.pop(context, true);
        },
        builder: (context, state) => LoadView(
          bloc: context.read<PermissionsBloc>(),
          reload: const PermissionsRequested(),
          builder: (permissions) => FormPage(
            formKey: _form,
            footer: [
              if (canEdit) ...[
                ErrorText(state.error),
                SubmitButton(
                  label: 'Save',
                  busy: state.isBusy,
                  onPressed: _save,
                ),
              ],
            ],
            children: [
              if (!canEdit) const Text('This role cannot be changed here.'),
              TextFormField(
                controller: _name,
                enabled: canEdit && !(role?.isSystem ?? false),
                maxLength: 60,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: notEmpty,
              ),
              PermissionPicker(
                permissions: permissions,
                selected: _permissions,
                included: role?.isSuperAdmin ?? false
                    ? {for (final permission in permissions) permission.name}
                    : const {},
                enabled: canEdit,
                onChanged: (value) => setState(() => _permissions = value),
              ),
              if (canEdit && role != null && !role.isSystem)
                TextButton(
                  onPressed: state.isBusy ? null : _delete,
                  child: const Text('Delete role'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
