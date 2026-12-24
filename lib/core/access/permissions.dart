/// Permission names. They match PermissionCatalog.php in the API.
abstract final class Permissions {
  static const organizationView = 'organization.view';
  static const organizationUpdate = 'organization.update';
  static const membersView = 'members.view';
  static const membersManage = 'members.manage';
  static const rolesView = 'roles.view';
  static const rolesManage = 'roles.manage';
  static const notesWrite = 'notes.write';
  static const notesManage = 'notes.manage';
  // make_feature adds permissions here.
}
