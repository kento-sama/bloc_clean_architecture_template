/// Permission data needed by the UI, independent of the API response shape.
class Permission {
  const Permission({
    required this.id,
    required this.name,
    required this.guardName,
  });

  final String id;
  final String name;
  final String guardName;
}
