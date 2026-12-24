import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/bloc/submit_state.dart';
import '../../domain/entities/deletion.dart';
import '../../domain/usecases/delete_account.dart';

class DeletionPreviewRequested {
  const DeletionPreviewRequested();
}

class DeletionPreviewBloc
    extends LoadBloc<DeletionPreviewRequested, DeletionPreview> {
  DeletionPreviewBloc(PreviewDeletion previewDeletion) {
    on<DeletionPreviewRequested>(
      (event, emit) => load(emit, previewDeletion.call),
      transformer: restartable(),
    );
  }
}

class DeletionConfirmed {
  const DeletionConfirmed({
    required this.password,
    required this.deletesOrganization,
  });

  final String password;

  /// What the person has read and agreed to.
  final bool deletesOrganization;
}

class DeleteAccountBloc extends SubmitBloc<DeletionConfirmed, DeletionResult> {
  DeleteAccountBloc(DeleteAccount deleteAccount) {
    on<DeletionConfirmed>(
      (event, emit) => submit(
        emit,
        () => deleteAccount(
          event.password,
          deletesOrganization: event.deletesOrganization,
        ),
      ),
      transformer: droppable(),
    );
  }
}
