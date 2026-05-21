import 'package:supabase/supabase.dart';
import '../../core/exceptions/api_exception.dart';
import '../../core/supabase/supabase_client.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    // Validate input
    if (email.isEmpty || password.isEmpty) {
      throw BadRequestException(message: 'Email and password are required');
    }

    if (!email.contains('@')) {
      throw BadRequestException(message: 'Invalid email format');
    }

    if (password.length < 6) {
      throw BadRequestException(message: 'Password must be at least 6 characters');
    }

    try {
      // Authenticate with Supabase
      final response = await supabaseAdmin.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      final session = response.session;

      if (user == null || session == null) {
        throw UnauthorizedException(message: 'Authentication failed');
      }

      return {
        'user': {
          'id': user.id,
          'email': user.email,
          'user_metadata': user.userMetadata,
          'created_at': user.createdAt,
        },
        'access_token': session.accessToken,
        'refresh_token': session.refreshToken,
        'expires_in': session.expiresIn,
      };
    } on AuthException catch (e) {
      if (e.statusCode == '400') {
        throw BadRequestException(message: 'Invalid credentials');
      }
      throw UnauthorizedException(message: e.message);
    } catch (e) {
      throw UnauthorizedException(message: 'Login failed: ${e.toString()}');
    }
  }

  Future<void> logout() async {
    try {
      await supabaseAdmin.auth.signOut();
    } catch (e) {
      throw UnauthorizedException(message: 'Logout failed: ${e.toString()}');
    }
  }
}
