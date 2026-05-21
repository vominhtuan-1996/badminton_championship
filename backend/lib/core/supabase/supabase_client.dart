import 'package:supabase/supabase.dart';
import '../config/env_config.dart';

final supabaseClient = SupabaseClient(
  EnvConfig.supabaseUrl,
  EnvConfig.supabaseAnonKey,
);
