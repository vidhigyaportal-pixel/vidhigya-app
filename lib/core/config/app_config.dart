import 'package:flutter/foundation.dart';

/// Which backend the app talks to.
enum AppBackend {
  /// In-memory mock backend with static seed data. No network calls are made
  /// to Supabase, edge functions or storage. Development builds only.
  mock,

  /// The real Supabase project configured in `.env`.
  live,
}

/// Central switch between DEVELOPMENT MODE (static/mock data, static OTP) and
/// the live Supabase backend.
///
/// Selection (`--dart-define=BACKEND=...`):
///   * `flutter run`                          → mock backend (default)
///   * `flutter run --dart-define=BACKEND=live` → live Supabase backend
///   * `flutter build apk --release`          → ALWAYS live backend
///
/// Release builds can never enter development mode: [kReleaseMode] is a
/// compile-time constant, so in release the mock backend and the static OTP
/// bypass are unreachable and tree-shaken out of the binary, whatever
/// `--dart-define` values are passed.
class AppConfig {
  AppConfig._();

  static const String _backendFlag = String.fromEnvironment(
    'BACKEND',
    defaultValue: 'mock',
  );

  /// True when the app runs against the in-memory mock backend.
  static const bool isDevelopmentMode = !kReleaseMode && _backendFlag != 'live';

  static AppBackend get backend =>
      isDevelopmentMode ? AppBackend.mock : AppBackend.live;

  /// Static OTP login is only ever available together with the mock backend.
  static const bool devAuthEnabled = isDevelopmentMode;
}
