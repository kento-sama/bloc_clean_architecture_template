import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/auth/presentation/bloc/session_bloc.dart';

const sessionRefreshInterval = Duration(minutes: 1);

/// Keeps the rights on the screen up to date: when the signed-in part of the
/// app opens, when the app returns to the front, and every minute in between.
/// It is inside the shell, so it stops after the sign-out.
class SessionRefresher extends StatefulWidget {
  const SessionRefresher({super.key, required this.child});

  final Widget child;

  @override
  State<SessionRefresher> createState() => _SessionRefresherState();
}

class _SessionRefresherState extends State<SessionRefresher> {
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  /// Hidden apps wait until somebody looks at them again.
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(sessionRefreshInterval, (_) {
      if (_isVisible) _refresh();
    });
    _lifecycle = AppLifecycleListener(
      onHide: () => _isVisible = false,
      onShow: () {
        _isVisible = true;
        _refresh();
      },
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() =>
      context.read<SessionBloc>().add(const SessionRefreshRequested());

  @override
  Widget build(BuildContext context) => widget.child;
}
