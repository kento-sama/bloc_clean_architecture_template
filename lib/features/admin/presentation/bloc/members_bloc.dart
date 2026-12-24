import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/entities/member.dart';
import '../../domain/usecases/member_use_cases.dart';

sealed class MembersEvent {
  const MembersEvent();
}

class MembersRequested extends MembersEvent {
  const MembersRequested();
}

class MembersBloc extends LoadBloc<MembersEvent, List<Member>> {
  MembersBloc(GetMembers getMembers) {
    on<MembersRequested>(
      (event, emit) => load(emit, getMembers.call),
      transformer: restartable(),
    );
  }
}
