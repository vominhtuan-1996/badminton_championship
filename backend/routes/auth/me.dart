import 'package:dart_frog/dart_frog.dart';
import '../../lib/core/middleware/auth_middleware.dart';

final List<Middleware> middleware = [authMiddleware()];

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != 'GET') {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    // Get user claims from context (provided by authMiddleware)
    final claims = context.userClaims;

    return Response.json(
      statusCode: 200,
      body: {
        'user': {
          'id': claims['sub'],
          'email': claims['email'],
          'name': claims['name'],
          'avatar_url': claims['picture'],
          'aud': claims['aud'],
        },
        'iat': claims['iat'],
        'exp': claims['exp'],
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Failed to get user: ${e.toString()}'},
    );
  }
}
