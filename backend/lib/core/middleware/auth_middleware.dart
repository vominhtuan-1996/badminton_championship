import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import '../exceptions/api_exception.dart';

Map<String, dynamic> _decodeJWT(String token) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) throw FormatException('Invalid token format');

    final payload = parts[1];
    // Add padding if needed
    final padded = payload + ('=' * (4 - payload.length % 4));
    final decoded = String.fromCharCodes(base64Url.decode(padded));

    return jsonDecode(decoded) as Map<String, dynamic>;
  } catch (e) {
    throw UnauthorizedException('Invalid token: ${e.toString()}');
  }
}

extension AuthContextExtension on RequestContext {
  Map<String, dynamic> get userClaims => read<Map<String, dynamic>>();
  String get userId => userClaims['sub'] ?? '';
  String get userEmail => userClaims['email'] ?? '';
}

Middleware authMiddleware() {
  return (handler) => (context) async {
    final authHeader = context.request.headers['authorization'];

    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      throw UnauthorizedException('Missing or invalid authorization header');
    }

    final token = authHeader.substring(7);

    try {
      final claims = _decodeJWT(token);

      // Verify token expiration
      final exp = claims['exp'] as int?;
      if (exp == null) {
        throw UnauthorizedException('Token missing expiration');
      }

      final expirationTime = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      if (expirationTime.isBefore(DateTime.now())) {
        throw UnauthorizedException('Token expired');
      }

      // Verify required claims
      if (claims['sub'] == null || claims['email'] == null) {
        throw UnauthorizedException('Token missing required claims');
      }

      return handler(context.provide<Map<String, dynamic>>(() => claims));
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw UnauthorizedException('Token verification failed: ${e.toString()}');
    }
  };
}
