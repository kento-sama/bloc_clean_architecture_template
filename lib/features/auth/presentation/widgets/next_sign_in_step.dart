import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/bloc/submit_state.dart';
import '../../../../core/format.dart';
import '../../domain/entities/sign_in_result.dart';
import '../bloc/sign_in_bloc.dart';

String verifyPath(String email) =>
    Uri(path: '/verify', queryParameters: {'email': email}).toString();

/// For the listener of a [SignInBloc]: opens what is still missing.
Future<void> nextSignInStep(
  BuildContext context,
  SubmitState<SignInResult> state,
) async {
  switch (state.result) {
    case null || SignedIn():
      break; // The router opens the first screen.
    case CodeRequired(:final challengeId, :final method):
      context.go(
        Uri(
          path: '/code',
          queryParameters: {'challenge': challengeId, 'method': method},
        ).toString(),
      );
    case EmailUnverified(:final email):
      context.go(verifyPath(email));
    case final AccountLeaving leaving:
      final bloc = context.read<SignInBloc>();
      if (await _wantsToKeepAccount(context, leaving)) {
        if (!bloc.isClosed) bloc.add(KeepAccountChosen(leaving.ticket));
      } else if (context.mounted) {
        // A code works once, so its screen is of no use any more.
        context.go('/login');
      }
  }
}

Future<bool> _wantsToKeepAccount(
  BuildContext context,
  AccountLeaving leaving,
) async {
  final date = formatDate(leaving.dueAt);
  final keeps = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      scrollable: true,
      title: const Text('Keep your account?'),
      content: Text(
        leaving.deletesOrganization
            ? 'Your account and your whole organization will be deleted on '
                  '$date. '
                  'You can still keep them.'
            : 'Your account will be deleted on $date. You can still keep it.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Not now'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('Keep my account'),
        ),
      ],
    ),
  );
  return keeps ?? false;
}
