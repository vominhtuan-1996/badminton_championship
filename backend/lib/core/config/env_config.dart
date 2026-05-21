import 'dart:io';

class EnvConfig {
  static final String supabaseUrl = Platform.environment['SUPABASE_URL'] ?? '';
  static final String supabaseAnonKey = Platform.environment['SUPABASE_ANON_KEY'] ?? '';
  static final String supabaseServiceKey = Platform.environment['SUPABASE_SERVICE_KEY'] ?? '';
  static final int port = int.parse(Platform.environment['PORT'] ?? '8080');

  static bool get isProduction => Platform.environment['ENVIRONMENT'] == 'production';
}
