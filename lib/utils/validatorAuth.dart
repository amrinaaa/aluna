import 'package:email_validator/email_validator.dart';

class Validators {
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return "Username tidak boleh kosong";
    } else if (value.length < 3) {
      return "Username minimal 3 karakter";
    } else if (value.length > 20) {
      return "Username maksimal 20 karakter";
    } else if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
      return "Username hanya boleh huruf, angka, dan underscore";
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return "Email tidak boleh kosong";
    } else if (!EmailValidator.validate(value)) {
      return "Format email tidak valid";
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Password tidak boleh kosong";
    } else if (value.length < 6) {
      return "Password minimal 6 karakter";
    }
    return null;
  }
}
