class User {
  const User({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.email,
    required this.roles,
    required this.status,
  });

  final String id;
  final String firstName;
  final String middleName;
  final String lastName;
  final String email;
  final List<String> roles;
  final String status;
  String get name => [
    firstName,
    middleName,
    lastName,
  ].where((part) => part.isNotEmpty).join(' ');
}
