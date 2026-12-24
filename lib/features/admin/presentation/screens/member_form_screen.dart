import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/access/permissions.dart';
import '../../../../core/bloc/submit_state.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/forms.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_context.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/role.dart';
import '../bloc/member_form_bloc.dart';
import '../bloc/permissions_bloc.dart';
import '../bloc/roles_bloc.dart';
import '../widgets/permission_picker.dart';

/// Adds, changes or removes a member.
class MemberFormScreen extends StatelessWidget {
  const MemberFormScreen({super.key, required this.member});

  /// Null for a new member.
  final Member? member;

  /// True when something was saved, so the list has to load again.
  static Future<bool> open(BuildContext context, Member? member) async =>
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => MemberFormScreen(member: member)),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => di<MemberFormBloc>()),
      // These load when they are shown, so only for people who may see roles.
      BlocProvider(create: (_) => di<RolesBloc>()..add(const RolesRequested())),
      BlocProvider(
        create: (_) => di<PermissionsBloc>()..add(const PermissionsRequested()),
      ),
    ],
    child: _MemberForm(member: member),
  );
}

class _MemberForm extends StatefulWidget {
  const _MemberForm({required this.member});

  final Member? member;

  @override
  State<_MemberForm> createState() => _MemberFormState();
}

class _MemberFormState extends State<_MemberForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.member?.name);
  late final _email = TextEditingController(text: widget.member?.email);
  final _pin = TextEditingController();
  late String? _roleId = widget.member?.roleId;
  late bool _isActive = widget.member?.isActive ?? true;
  late Set<String> _permissions = widget.member?.permissions ?? const {};

  late final _isSelf =
      widget.member?.id == context.read<SessionBloc>().state.session?.user.id;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pin.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final draft = MemberDraft(
      name: _name.text.trim(),
      roleId: _roleId,
      email: optionalText(_email),
      pin: optionalText(_pin),
      permissions: _permissions,
      isActive: _isActive,
    );
    context.read<MemberFormBloc>().add(
      MemberSaved(draft, before: widget.member),
    );
  }

  Future<void> _remove() async {
    final member = widget.member!;
    final confirmed = await confirm(
      context,
      title: 'Remove ${member.name}?',
      message: 'They are signed out at once. What they made is kept.',
      action: 'Remove',
    );
    if (confirmed && mounted) {
      context.read<MemberFormBloc>().add(MemberRemoved(member.id));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.member == null ? 'Add member' : 'Edit member'),
    ),
    body: BlocConsumer<MemberFormBloc, SubmitState<void>>(
      listener: (context, state) {
        if (state.isDone) Navigator.pop(context, true);
      },
      // Roles need their own permission. Without it only the rest can be
      // edited.
      builder: (context, state) =>
          context.watchAccess().can(Permissions.rolesView)
          ? LoadView(
              bloc: context.read<RolesBloc>(),
              reload: const RolesRequested(),
              builder: (roles) => _fields(
                state,
                roles: roles,
                permissions:
                    context.watch<PermissionsBloc>().state.data ?? const [],
              ),
            )
          : _fields(state),
    ),
  );

  /// Without [roles] the role cannot be seen or changed.
  Widget _fields(
    SubmitState<void> state, {
    List<Role>? roles,
    List<PermissionInfo> permissions = const [],
  }) {
    final role = roles?.where((role) => role.id == _roleId).firstOrNull;
    return FormPage(
      formKey: _form,
      footer: [
        ErrorText(state.error),
        SubmitButton(label: 'Save', busy: state.isBusy, onPressed: _save),
      ],
      children: [
        TextFormField(
          controller: _name,
          maxLength: 120,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Name'),
          validator: notEmpty,
        ),
        if (roles != null)
          DropdownButtonFormField<String>(
            initialValue: role?.id,
            decoration: InputDecoration(
              labelText: 'Role',
              helperText: _isSelf ? 'You cannot change your own role' : null,
            ),
            items: [
              for (final role in roles)
                DropdownMenuItem(value: role.id, child: Text(role.name)),
            ],
            onChanged: _isSelf ? null : (id) => setState(() => _roleId = id),
            validator: (value) => _roleId == null ? 'Choose a role.' : null,
          ),
        if (AppConfig.pinSignIn)
          TextFormField(
            controller: _pin,
            keyboardType: TextInputType.number,
            obscureText: true,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: InputDecoration(
              labelText: widget.member?.hasPin ?? false
                  ? 'New PIN (leave empty to keep it)'
                  : 'PIN with 4 to 6 digits',
            ),
            validator: (value) =>
                value!.isEmpty || value.length >= 4 ? null : 'Too short.',
          ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: AppConfig.pinSignIn ? 'Email (optional)' : 'Email',
            helperText:
                'Needed to sign in with a password. They choose '
                '"Join an organization" in the app.',
            helperMaxLines: 2,
          ),
          validator: (value) => AppConfig.pinSignIn && value!.trim().isEmpty
              ? null
              : validEmail(value),
        ),
        if (widget.member != null && !_isSelf)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Can sign in'),
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
          ),
        if (permissions.isNotEmpty && !_isSelf)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Extra permissions'),
            subtitle: const Text('On top of the role'),
            children: [
              PermissionPicker(
                permissions: permissions,
                selected: _permissions,
                included: role?.permissions ?? const {},
                onChanged: (value) => setState(() => _permissions = value),
              ),
            ],
          ),
        if (widget.member != null && !_isSelf)
          TextButton(
            onPressed: state.isBusy ? null : _remove,
            child: const Text('Remove from the organization'),
          ),
      ],
    );
  }
}
