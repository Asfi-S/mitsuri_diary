import 'package:intl/intl.dart';

class AsfinDate {
  static String format(DateTime dt) {
    return DateFormat('dd.MM.yyyy • HH:mm').format(dt);
  }
}
