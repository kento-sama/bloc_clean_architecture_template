import 'package:intl/intl.dart';

String formatDate(DateTime time) => DateFormat.yMMMd().format(time);

String formatDateTime(DateTime time) =>
    DateFormat.yMMMd().add_jm().format(time);
