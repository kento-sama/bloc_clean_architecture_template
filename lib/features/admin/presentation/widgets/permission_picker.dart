import 'package:material_ui/material_ui.dart';

import '../../../auth/presentation/bloc/session_context.dart';
import '../../domain/entities/role.dart';

/// Checkboxes by group. Nobody can hand out a permission that they do not
/// have themselves; the server refuses it as well.
class PermissionPicker extends StatelessWidget {
  const PermissionPicker({
    super.key,
    required this.permissions,
    required this.selected,
    required this.onChanged,
    this.included = const {},
    this.enabled = true,
  });

  final List<PermissionInfo> permissions;
  final Set<String> selected;

  /// Already part of the role, so they are shown as on.
  final Set<String> included;
  final ValueChanged<Set<String>> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final access = context.watchAccess();
    final groups = <String, List<PermissionInfo>>{};
    for (final permission in permissions) {
      groups.putIfAbsent(permission.group, () => []).add(permission);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: group, value: items) in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(group, style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final permission in items)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(permission.label),
              value:
                  included.contains(permission.name) ||
                  selected.contains(permission.name),
              onChanged:
                  !enabled ||
                      included.contains(permission.name) ||
                      !access.can(permission.name)
                  ? null
                  : (on) => onChanged({
                      for (final name in selected)
                        if (name != permission.name) name,
                      if (on!) permission.name,
                    }),
            ),
        ],
      ],
    );
  }
}
