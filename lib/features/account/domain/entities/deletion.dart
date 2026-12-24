import 'package:equatable/equatable.dart';

/// What the server would delete.
class DeletionPreview extends Equatable {
  const DeletionPreview({
    required this.deletesOrganization,
    required this.days,
  });

  /// True for the only owner. Without them nobody could manage the organization.
  final bool deletesOrganization;

  /// Time to change one's mind.
  final int days;

  @override
  List<Object?> get props => [deletesOrganization, days];
}

sealed class DeletionResult extends Equatable {
  const DeletionResult();

  @override
  List<Object?> get props => [];
}

/// The account will be deleted, and the person is signed out.
class DeletionStarted extends DeletionResult {
  const DeletionStarted();
}

/// Another owner joined or left, so the person agreed to something else than
/// what would happen now. Nothing was deleted.
class DeletionChanged extends DeletionResult {
  const DeletionChanged(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
