import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/usecases/role_use_cases.dart';

sealed class RoleFormEvent {
  const RoleFormEvent();
}

class RoleSaved extends RoleFormEvent {
  const RoleSaved({
    required this.id,
    required this.name,
    required this.permissions,
  });

  /// Null for a new role.
  final String? id;
  final String name;
  final Set<String> permissions;
}

class RoleDeleted extends RoleFormEvent {
  const RoleDeleted(this.id);

  final String id;
}

class RoleFormBloc extends SubmitBloc<RoleFormEvent, void> {
  RoleFormBloc({required SaveRole saveRole, required DeleteRole deleteRole}) {
    on<RoleFormEvent>(
      (event, emit) => submit(
        emit,
        () => switch (event) {
          RoleSaved(:final id, :final name, :final permissions) => saveRole(
            id: id,
            name: name,
            permissions: permissions,
          ),
          RoleDeleted(:final id) => deleteRole(id),
        },
      ),
      transformer: droppable(),
    );
  }
}
