import 'package:supabase/supabase.dart';
import '../config/env_config.dart';

// Supabase admin client using SERVICE KEY (bypasses RLS, admin operations only)
// Used for: JWT verification, user profile access, token validation
final supabaseAdmin = SupabaseClient(
  EnvConfig.supabaseUrl,
  EnvConfig.supabaseServiceKey,
);

// Keep legacy reference for backward compatibility
final supabaseClient = supabaseAdmin;
