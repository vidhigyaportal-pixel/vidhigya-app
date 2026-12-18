import '../config/app_config.dart';

/// DEVELOPMENT-ONLY static login credentials.
///
/// Only honoured while [AppConfig.devAuthEnabled] is true, which is a
/// compile-time `false` in release builds.
class DevCredentials {
  DevCredentials._();

  static const String phone = '9549534401';
  static const String otp = '123456';

  /// Fixed id of the mock student; matches the seed rows in the mock backend.
  static const String userId = '00000000-0000-4000-8000-000000009549';
  static const String name = 'Vidhigya Student';
  static const String classLevel = '12';
  static const String targetExam = 'IIT-JEE';

  /// Compares the last 10 digits, so "+91 95495 34401" also matches.
  static bool isDevPhone(String input) {
    if (!AppConfig.devAuthEnabled) return false;
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return false;
    return digits.substring(digits.length - 10) == phone;
  }
}
