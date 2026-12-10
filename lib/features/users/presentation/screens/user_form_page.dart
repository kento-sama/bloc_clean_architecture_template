import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:clean_bloc/core/presentation/error_message.dart';
import 'package:clean_bloc/core/presentation/app_back_button.dart';
import 'package:clean_bloc/core/presentation/responsive_layout.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';
import 'package:clean_bloc/features/users/presentation/cubits/user_cubit.dart';
import 'package:clean_bloc/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:clean_bloc/features/users/user_config.dart';

class UserFormPage extends StatefulWidget {
  const UserFormPage({required this.user, super.key});

  final User user;

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _middleName;
  late final TextEditingController _lastName;
  String _status = 'active';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _firstName = TextEditingController(text: widget.user.firstName);
    _middleName = TextEditingController(text: widget.user.middleName);
    _lastName = TextEditingController(text: widget.user.lastName);
    _status = widget.user.status == 'suspended' ? 'suspended' : 'active';
  }

  @override
  void dispose() {
    _firstName.dispose();
    _middleName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.value;
    if (user?.canAccess(userUpdatePermission) != true) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(fallback: userPath),
          title: const Text('Access denied'),
        ),
        body: const Center(
          child: Text('You are not authorized to manage this record.'),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallback: userPath),
        title: const Text('Edit user'),
      ),
      body: ResponsiveFormLayout(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _field(_firstName, 'First name', required: true),
              _field(_middleName, 'Middle name (optional)'),
              _field(_lastName, 'Last name', required: true),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'active', child: Text('Active')),
                  DropdownMenuItem(
                    value: 'suspended',
                    child: Text('Suspended'),
                  ),
                ],
                onChanged: _isSaving
                    ? null
                    : (value) => setState(() => _status = value ?? 'active'),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving...' : 'Save user'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool obscureText = false,
    bool validateEmail = false,
    String? helperText,
    TextInputType? keyboardType,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      enabled: !_isSaving,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return '$label is required';
        }
        if (validateEmail &&
            value != null &&
            value.isNotEmpty &&
            !value.contains('@')) {
          return 'Enter a valid email address';
        }
        return null;
      },
    ),
  );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final values = <String, Object?>{
      'first_name': _firstName.text.trim(),
      'middle_name': _middleName.text.trim().isEmpty
          ? null
          : _middleName.text.trim(),
      'last_name': _lastName.text.trim(),
      'status': _status,
    };

    try {
      await context.read<UserCubit>().updateUser(widget.user.id, values);
      if (mounted) context.go(userPath);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }
}
