import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A new record id. Version 7 sorts by time, which keeps indexes small.
String newId() => _uuid.v7();
