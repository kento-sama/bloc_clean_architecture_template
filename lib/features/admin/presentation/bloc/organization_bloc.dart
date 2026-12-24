import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../domain/usecases/update_organization.dart';

class OrganizationSaved {
  const OrganizationSaved({required this.name});

  final String name;
}

class OrganizationBloc extends SubmitBloc<OrganizationSaved, void> {
  OrganizationBloc(UpdateOrganization updateOrganization) {
    on<OrganizationSaved>(
      (event, emit) => submit(emit, () => updateOrganization(name: event.name)),
      transformer: droppable(),
    );
  }
}
