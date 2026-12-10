import 'package:flutter/foundation.dart';

/// Build-time configuration, passed with --dart-define.
///
/// Defaults target the local Supabase stack started with `supabase start`.
/// The Android emulator reaches the host machine through 10.0.2.2.
abstract final class Env {
  static const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Local stack anon key. `supabase status` prints it; the default below is
  /// the public demo key every local Supabase install ships with, so it only
  /// works against a local stack and grants nothing in production.
  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0',
  );

  /// OpenRouteService key for snapping Mystery Routes to real roads.
  /// Empty means the app falls back to a straight-line route and says so.
  static const orsApiKey = String.fromEnvironment('ORS_API_KEY');

  static String get supabaseUrl {
    if (_supabaseUrl.isNotEmpty) return _supabaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:54321';
    }
    return 'http://127.0.0.1:54321';
  }

  static const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const userAgentPackage = 'com.velo.velo';
}
