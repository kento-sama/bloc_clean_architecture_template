import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/access/permissions.dart';
import '../../../../core/bloc/submit_state.dart';
import '../../../../core/di.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/forms.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_context.dart';
import '../bloc/organization_bloc.dart';

/// The settings of the organization. Add yours here, in OrganizationInfo and in
/// Modules/Organization of the API.
class OrganizationScreen extends StatelessWidget {
  const OrganizationScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<OrganizationBloc>(),
    child: const _OrganizationForm(),
  );
}

class _OrganizationForm extends StatefulWidget {
  const _OrganizationForm();

  @override
  State<_OrganizationForm> createState() => _OrganizationFormState();
}

class _OrganizationFormState extends State<_OrganizationForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: context.read<SessionBloc>().state.session?.organization.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<OrganizationBloc>().add(
      OrganizationSaved(name: _name.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = context.watchAccess().can(Permissions.organizationUpdate);
    return Scaffold(
      appBar: AppBar(title: const Text('Organization')),
      body: BlocConsumer<OrganizationBloc, SubmitState<void>>(
        listener: (context, state) {
          if (!state.isDone) return;
          showMessage(context, 'The settings were saved.');
          context.go('/more');
        },
        builder: (context, state) => FormPage(
          formKey: _form,
          footer: [
            if (canEdit) ...[
              ErrorText(state.error),
              SubmitButton(label: 'Save', busy: state.isBusy, onPressed: _save),
            ],
          ],
          children: [
            TextFormField(
              controller: _name,
              enabled: canEdit,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: notEmpty,
            ),
          ],
        ),
      ),
    );
  }
}
