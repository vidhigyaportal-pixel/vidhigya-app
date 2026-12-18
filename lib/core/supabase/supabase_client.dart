import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../config/app_config.dart';
import '../dev/mock_backend/mock_server_logic.dart';
import '../dev/mock_backend/mock_supabase_http_client.dart';

class SupabaseConfig {
  static String get url => AppConfig.isDevelopmentMode
      ? MockSupabaseHttpClient.baseUrl
      : dotenv.env['SUPABASE_URL'] ?? '';
  static String get anonKey => AppConfig.isDevelopmentMode
      ? MockServerLogic.anonKey
      : dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}

/// Initialises Supabase.
///
/// In development mode the client is backed by [MockSupabaseHttpClient], an
/// in-memory backend with static data: no request reaches a real server.
/// In production the real project from `.env` is used.
Future<void> initSupabase() async {
  if (!SupabaseConfig.isConfigured) return;
  if (AppConfig.isDevelopmentMode) {
    debugPrint('[Vidhigya] DEVELOPMENT MODE — using the local mock backend.');
  }
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
    httpClient: AppConfig.isDevelopmentMode ? MockSupabaseHttpClient() : null,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.implicit,
    ),
  );
}

SupabaseClient? get supabaseOrNull =>
    SupabaseConfig.isConfigured ? Supabase.instance.client : null;

/// Realtime (websocket) subscriptions have no mock counterpart; skip them in
/// development mode so no socket connection is attempted.
bool get realtimeEnabled => !AppConfig.isDevelopmentMode;
