import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/session_status.dart';
import '../bloc/session_bloc.dart';

/// Calls [onChanged] when the rights of the signed-in person change. Load data
/// again there if the server answers differently for other rights.
class RightsListener extends StatelessWidget {
  const RightsListener({
    super.key,
    required this.onChanged,
    required this.child,
  });

  final VoidCallback onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<SessionBloc, SessionStatus>(
        listenWhen: (before, after) =>
            after is SessionActive && before.access != after.access,
        listener: (context, status) => onChanged(),
        child: child,
      );
}
