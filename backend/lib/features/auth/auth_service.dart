import '../../core/exceptions/api_exception.dart';

class AuthService {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      throw BadRequestException(message: 'Email and password are required');
    }

    if (!email.contains('@')) {
      throw BadRequestException(message: 'Invalid email format');
    }

    if (password.length < 6) {
      throw BadRequestException(message: 'Password must be at least 6 characters');
    }

    return {
      'user_id': '123',
      'email': email,
      'token': 'jwt_token_here',
    };
  }

  Future<void> logout() async {
  }
}
