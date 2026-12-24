import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/entities/role.dart';
import '../../domain/usecases/role_use_cases.dart';

sealed class PermissionsEvent {
  const PermissionsEvent();
}

class PermissionsRequested extends PermissionsEvent {
  const PermissionsRequested();
}

class PermissionsBloc extends LoadBloc<PermissionsEvent, List<PermissionInfo>> {
  PermissionsBloc(GetPermissions getPermissions) {
    on<PermissionsRequested>(
      (event, emit) => load(emit, getPermissions.call),
      transformer: restartable(),
    );
  }
}
