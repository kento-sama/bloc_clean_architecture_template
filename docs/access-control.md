# Access control in the app

The server sends the person's permissions with each sign-in and each refresh. The server checks everything again, so the app only keeps the screens honest.

## Roles

Each organization has its own roles. The API creates these three:

| Role | Can do |
| --- | --- |
| owner | everything in the organization. The role cannot be changed or deleted |
| manager | everything except changing the organization, the audit log, and managing members and roles |
| member | see the organization, and write notes |

Owners can change the other two and create more. A superadmin is somebody of your own team, and is unrestricted.

The API also refuses some changes although the button is there, and the app shows its message:

- Nobody can give a permission that they do not have, or change a person who has more rights.
- Nobody can change their own role.
- The last owner cannot be removed or turned off.

## Three places

| Place | What it does | Where |
| --- | --- | --- |
| Router | sends a person away from a closed screen, also when a link is typed | `lib/app/route_access.dart` |
| Menu | leaves out screens that a person cannot open | `canOpen()` in `AppShell` and `MoreScreen` |
| Buttons | hides an action | `Guard(permission: …)` |

All of them ask the same object, `AccessControl`. It answers yes to everything for a superadmin, so a new check needs no extra code for that.

## Protect a screen

Add a line to the rules in `lib/app/route_access.dart`:

```dart
('/invoices', AccessRule([Permissions.invoicesView])),
```

- All permissions in the list are needed. `AccessRule()` means every signed-in person.
- The first match wins, so put a longer path above a shorter one.
- A screen without a rule stays closed.

## Protect a button

```dart
Guard(
  permission: Permissions.membersManage,
  child: FloatingActionButton.extended(…),
)
```

For anything else, ask directly in `build`: `context.watchAccess().can(Permissions.notesManage)`. Both are in `lib/features/auth/presentation`.

## Add a permission

1. Add it in the API first: in `PermissionCatalog.php`, and on the route that it protects. Then run `php artisan app:sync-permissions` there.
2. Add the name to `lib/core/access/permissions.dart`. It must be spelled the same. [The command for a new feature](how-to.md#add-a-feature) adds `<feature>.view` here by itself.
3. Use it in a rule or a `Guard`.
4. Add it to the lists in `test/support/harness.dart`, and a case to `test/widget/access_test.dart`.

Never compare the name of a role. An owner can change what a role may do.

## When rights change

New rights arrive within a minute. The router then checks the open screen again and closes it if needed. If somebody was removed or turned off, the app signs out.
