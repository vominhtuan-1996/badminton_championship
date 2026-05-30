class AppConstants {
  static const String appName = 'Badminton Championship';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'http://localhost:8080';
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Google OAuth — Web Client ID từ Google Cloud Console
  // Lấy tại: console.cloud.google.com → Credentials → OAuth 2.0 Client IDs → Web client
  static const String googleWebClientId =
      '404938831971-064h82s14o3mvk68rtkie1k5fi3tg8on.apps.googleusercontent.com';

  // Supabase Configuration
  static const String supabaseUrl = 'https://ijnxnsntwzgdmsjzlmmt.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imlqbnhuc250d3pnZG1zanpsbW10Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU4NTgyNTUsImV4cCI6MjA5MTQzNDI1NX0.BuaNtTzP2l1j-1CLKRSsb31OU1KETV4nHWvL6Cbdq7c';

  // Secure Storage Keys
  static const String tokenKey        = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey       = 'user_id';
  static const String userEmailKey    = 'user_email';
  static const String userNameKey     = 'user_name';
  static const String userProviderKey = 'user_provider';

  // Routes
  static const String loginRoute     = '/login';
  static const String registerRoute  = '/register';
  static const String verifyOtpRoute = '/verify-otp';
  static const String homeRoute        = '/home';
  static const String matchNewRoute    = '/matches/new';
}
