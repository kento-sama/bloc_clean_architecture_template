import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/brand/brand_logo.dart';
import '../core/di.dart';
import '../core/network/api_client.dart';
import '../core/widgets/layout.dart';
import '../features/auth/domain/entities/session_status.dart';
import '../features/auth/presentation/bloc/session_bloc.dart';
import 'route_access.dart';
import 'session_refresher.dart';

typedef _Tab = ({int branch, String path, String label, IconData icon});

/// The branch is the position of the tab's routes in router.dart. Home and
/// More are open to everybody, because a bar needs at least two tabs.
const List<_Tab> _tabs = [
  (branch: 0, path: '/home', label: 'Home', icon: Icons.home),
  (branch: 1, path: '/notes', label: 'Notes', icon: Icons.sticky_note_2),
  // make_feature adds tabs here.
  (branch: 2, path: '/more', label: 'More', icon: Icons.menu),
];

/// The frame around all signed-in screens. It shows only the tabs that this
/// person may open, and it keeps their rights up to date.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    // After signing out the screens below must not build once more.
    final status = context.watch<SessionBloc>().state;
    if (status is! SessionActive) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final tabs = _tabs
        .where((tab) => canOpen(tab.path, status.access))
        .toList();
    final selected = tabs.indexWhere((tab) => tab.branch == shell.currentIndex);

    void open(int index) {
      final branch = tabs[index].branch;
      // Tapping the open tab goes back to its first screen.
      shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
    }

    // With their own messenger, screens show messages above their own bar at
    // the bottom instead of over it.
    final screens = ScaffoldMessenger(
      child: _UpdateBanner(child: SessionRefresher(child: shell)),
    );
    final size = MediaQuery.sizeOf(context);
    if (size.width >= Breakpoints.sideMenu) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: selected < 0 ? null : selected,
                onDestinationSelected: open,
                labelType: NavigationRailLabelType.all,
                scrollable: true,
                // A phone on its side has no height to spare.
                leading: size.height < 600
                    ? null
                    : const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: BrandMark(size: 40),
                      ),
                destinations: [
                  for (final tab in tabs)
                    NavigationRailDestination(
                      icon: Icon(tab.icon),
                      label: Text(tab.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: screens),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: screens,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: open,
        destinations: [
          for (final tab in tabs)
            NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
}

/// Asks for an update at the top of every screen, because the server no longer
/// answers this version.
class _UpdateBanner extends StatefulWidget {
  const _UpdateBanner({required this.child});

  final Widget child;

  @override
  State<_UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<_UpdateBanner> {
  final _isRequired = di<ApiClient>().updateRequired;

  @override
  void initState() {
    super.initState();
    _isRequired.addListener(_changed);
    if (_isRequired.value) _changed();
  }

  @override
  void dispose() {
    _isRequired.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    // The messenger cannot change while the widgets are being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _show();
    });
  }

  void _show() {
    final messenger = ScaffoldMessenger.of(context)..clearMaterialBanners();
    if (!_isRequired.value) return;
    messenger.showMaterialBanner(
      MaterialBanner(
        leading: const Icon(Icons.system_update),
        content: const Text(
          'This version of the app is too old. Please update the app.',
        ),
        actions: [
          TextButton(
            onPressed: messenger.hideCurrentMaterialBanner,
            child: const Text('Later'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
