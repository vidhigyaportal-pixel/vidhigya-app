import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase/supabase_client.dart' as core;

class SupabaseService {
  SupabaseService._();

  // Single access point for the Supabase client.
  static SupabaseClient get client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError('Supabase is not configured. Check your .env values.');
    }
    return Supabase.instance.client;
  }
}

class SupabaseConfig {
  SupabaseConfig._();

  // Validate required environment variables are present (always true in
  // development mode, where the local mock backend is used).
  static bool get isConfigured => core.SupabaseConfig.isConfigured;
}
