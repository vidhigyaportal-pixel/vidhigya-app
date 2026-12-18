import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app.dart';
import 'core/config/app_config.dart';
import 'core/providers.dart';
import 'core/storage/preferences.dart';
import 'core/supabase/supabase_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Development mode runs on the local mock backend and needs no .env values.
  await dotenv.load(
    fileName: '.env',
    isOptional: AppConfig.isDevelopmentMode,
  );
  await initSupabase();
  final prefs = await Prefs.create();
  runApp(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const VidhigyaApp(),
    ),
  );
}
