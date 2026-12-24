import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/entities/pin_person.dart';
import '../../domain/usecases/sign_in.dart';

class PinPeopleRequested {
  const PinPeopleRequested();
}

class PinPeopleBloc extends LoadBloc<PinPeopleRequested, List<PinPerson>> {
  PinPeopleBloc(GetPinPeople getPinPeople) {
    on<PinPeopleRequested>(
      (event, emit) => load(emit, getPinPeople.call),
      transformer: restartable(),
    );
  }
}
