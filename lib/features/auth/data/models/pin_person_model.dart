import '../../domain/entities/pin_person.dart';

class PinPersonModel extends PinPerson {
  PinPersonModel.fromJson(Map<String, dynamic> json)
    : super(id: json['id'] as String, name: json['name'] as String);
}
