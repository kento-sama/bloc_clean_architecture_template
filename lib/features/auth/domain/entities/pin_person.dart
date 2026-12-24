import 'package:equatable/equatable.dart';

/// Somebody who can sign in with a PIN on this device.
class PinPerson extends Equatable {
  const PinPerson({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
