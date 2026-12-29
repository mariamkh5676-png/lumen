
import 'app_strings.dart';

class Validators {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return translate('errRequired');
    return null;
  }

  static String? email(String? value) {
    final empty = required(value);
    if (empty != null) return empty;
    if (!_emailPattern.hasMatch(value!.trim())) return translate('errEmail');
    return null;
  }

  static String? password(String? value) {
    final empty = required(value);
    if (empty != null) return empty;
    if (value!.length < 6) return translate('errPassword');
    return null;
  }
}