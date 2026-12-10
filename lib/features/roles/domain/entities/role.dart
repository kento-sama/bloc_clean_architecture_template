/// A role with its assigned permission names.
class Role {
  const Role({required this.id, required this.name, required this.permissions});

  final String id;
  final String name;
  final List<String> permissions;
}
