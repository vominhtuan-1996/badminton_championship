import 'package:dart_frog/dart_frog.dart';
import '../../lib/features/auth/auth_service.dart';
import '../../lib/core/exceptions/api_exception.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != 'POST') {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final json = await context.request.json() as Map<String, dynamic>;
    final email = json['email'] as String?;
    final password = json['password'] as String?;

    if (email == null || password == null) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Email and password are required'},
      );
    }

    final authService = AuthService();
    final result = await authService.login(email: email, password: password);

    return Response.json(
      statusCode: 200,
      body: result,
    );
  } on BadRequestException catch (e) {
    return Response.json(
      statusCode: 400,
      body: {'error': e.message},
    );
  } on UnauthorizedException catch (e) {
    return Response.json(
      statusCode: 401,
      body: {'error': e.message},
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Server error: ${e.toString()}'},
    );
  }
}
