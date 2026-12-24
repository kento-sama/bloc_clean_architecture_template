import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/access/access_control.dart';
import '../../domain/entities/session.dart';
import 'session_bloc.dart';

/// Shortcuts for `build` methods. The widget builds again after a change.
extension SessionContext on BuildContext {
  /// The signed-in session. Only for screens behind the sign-in.
  Session watchSession() => watch<SessionBloc>().state.session!;

  /// The rights of the person. No rights when nobody is signed in.
  AccessControl watchAccess() =>
      select((SessionBloc bloc) => bloc.state.access);
}
