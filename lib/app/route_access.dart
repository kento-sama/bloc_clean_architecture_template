import '../core/access/access_control.dart';
import '../core/access/permissions.dart';

/// What each screen needs. The first match wins, so longer paths come first.
/// The router uses this list for every navigation, also for typed links, and
/// the menus use it to hide what a person cannot open.
const _rules = <(String, AccessRule)>[
  ('/home', AccessRule()),
  ('/notes', AccessRule([Permissions.notesWrite])),
  ('/more/members', AccessRule([Permissions.membersView])),
  ('/more/roles', AccessRule([Permissions.rolesView])),
  ('/more/organization', AccessRule([Permissions.organizationView])),
  ('/more/account', AccessRule()),
  // make_feature adds rules here.
  ('/more', AccessRule()),
];

/// Where everybody starts after signing in. It must be open to everybody.
const homePath = '/home';

bool canOpen(String path, AccessControl access) {
  for (final (prefix, rule) in _rules) {
    if (path == prefix || path.startsWith('$prefix/')) {
      return access.allows(rule);
    }
  }
  // A screen without a rule stays closed, so forgetting one is noticed.
  return false;
}
