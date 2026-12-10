import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:clean_bloc/core/presentation/error_message.dart';
import 'package:clean_bloc/core/presentation/app_back_button.dart';
import 'package:clean_bloc/core/presentation/responsive_choice_list.dart';
import 'package:clean_bloc/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:clean_bloc/features/roles/presentation/cubits/role_cubit.dart';
import 'package:clean_bloc/features/roles/role_config.dart';
import 'package:clean_bloc/features/users/domain/entities/user.dart';
import 'package:clean_bloc/features/users/presentation/cubits/user_cubit.dart';
import 'package:clean_bloc/features/users/user_config.dart';

class UserRolesPage extends StatefulWidget {
  const UserRolesPage({required this.user, super.key});

  final User user;

  @override
  State<UserRolesPage> createState() => _UserRolesPageState();
}

class _UserRolesPageState extends State<UserRolesPage> {
  // The selected set reflects this user's assigned roles.
  late final Set<String> _selected = widget.user.roles.toSet();
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthCubit>().state.value;
    if (currentUser?.canAccess(userAssignRolesPermission) != true ||
        currentUser?.canAccess(roleListPermission) != true) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(fallback: userPath),
          title: Text('Roles for ${widget.user.name}'),
        ),
        body: const Center(
          child: Text('You are not authorized to manage user roles.'),
        ),
      );
    }

    final roles = context.watch<RoleCubit>().state;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallback: userPath),
        title: Text('Roles for ${widget.user.name}'),
      ),
      body: roles.isLoading
          ? const Center(child: CircularProgressIndicator())
          : roles.hasError
          ? _LoadError(
              message: errorMessage(roles.error!),
              onRetry: () => context.read<RoleCubit>().load(),
            )
          : Builder(
              builder: (_) {
                final page = roles.value;
                // Retain assignments that are no longer in the available role list
                // so they can still be removed.
                final catalog =
                    page?.map((role) => role.name).toList() ?? const <String>[];
                final names = {...catalog, ..._selected}.toList()..sort();
                return Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Saving replaces the complete role list. '
                        'Every user must retain at least one role.',
                      ),
                    ),
                    Expanded(
                      child: names.isEmpty
                          ? const Center(child: Text('No roles available.'))
                          : ResponsiveChoiceList(
                              choices: names,
                              isSelected: _selected.contains,
                              isSaving: _isSaving,
                              onChanged: _changeRole,
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: FilledButton.icon(
                        onPressed: _isSaving || _selected.isEmpty
                            ? null
                            : _save,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save roles'),
                      ),
                    ),
                    if (_isSaving) const LinearProgressIndicator(),
                  ],
                );
              },
            ),
    );
  }

  void _changeRole(String name, bool assign) {
    setState(() {
      if (assign) {
        _selected.add(name);
      } else {
        _selected.remove(name);
      }
    });
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await context.read<UserCubit>().updateRoles(
        widget.user.id,
        _selected.toList()..sort(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Roles updated.')));
      setState(() => _isSaving = false);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
