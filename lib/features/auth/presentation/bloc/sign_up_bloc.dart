import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/entities/new_account.dart';
import '../../domain/usecases/sign_up.dart';

sealed class SignUpEvent {
  const SignUpEvent();
}

class OrganizationCreated extends SignUpEvent {
  const OrganizationCreated(this.account, this.organizationName);

  final NewAccount account;
  final String organizationName;
}

class OrganizationJoined extends SignUpEvent {
  const OrganizationJoined(this.account);

  final NewAccount account;
}

class SignUpBloc extends SubmitBloc<SignUpEvent, void> {
  SignUpBloc({
    required CreateOrganization createOrganization,
    required JoinOrganization joinOrganization,
  }) {
    on<SignUpEvent>(
      (event, emit) => submit(
        emit,
        () => switch (event) {
          OrganizationCreated(:final account, :final organizationName) =>
            createOrganization(account, organizationName: organizationName),
          OrganizationJoined(:final account) => joinOrganization(account),
        },
      ),
      transformer: droppable(),
    );
  }
}
