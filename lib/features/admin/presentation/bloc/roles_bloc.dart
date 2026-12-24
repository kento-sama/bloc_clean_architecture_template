import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/entities/role.dart';
import '../../domain/usecases/role_use_cases.dart';

sealed class RolesEvent {
  const RolesEvent();
}

class RolesRequested extends RolesEvent {
  const RolesRequested();
}

class RolesBloc extends LoadBloc<RolesEvent, List<Role>> {
  RolesBloc(GetRoles getRoles) {
    on<RolesRequested>(
      (event, emit) => load(emit, getRoles.call),
      transformer: restartable(),
    );
  }
}
