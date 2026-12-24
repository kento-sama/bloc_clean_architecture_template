import 'package:flutter/widgets.dart';

import '../../../../core/access/access_control.dart';
import '../bloc/session_context.dart';

/// Shows [child] only to people who may use it. This is for a tidy screen.
/// The server checks the same rule again.
class Guard extends StatelessWidget {
  Guard({
    super.key,
    required String permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  }) : rule = AccessRule([permission]);

  final AccessRule rule;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context) =>
      context.watchAccess().allows(rule) ? child : fallback;
}
