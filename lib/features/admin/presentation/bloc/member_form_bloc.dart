import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/entities/member.dart';
import '../../domain/usecases/member_use_cases.dart';

sealed class MemberFormEvent {
  const MemberFormEvent();
}

class MemberSaved extends MemberFormEvent {
  const MemberSaved(this.draft, {this.before});

  final MemberDraft draft;

  /// Null for a new member.
  final Member? before;
}

class MemberRemoved extends MemberFormEvent {
  const MemberRemoved(this.id);

  final String id;
}

class MemberFormBloc extends SubmitBloc<MemberFormEvent, void> {
  MemberFormBloc({
    required SaveMember saveMember,
    required RemoveMember removeMember,
  }) {
    on<MemberFormEvent>(
      (event, emit) => submit(
        emit,
        () => switch (event) {
          MemberSaved(:final draft, :final before) => saveMember(
            draft,
            before: before,
          ),
          MemberRemoved(:final id) => removeMember(id),
        },
      ),
      transformer: droppable(),
    );
  }
}
