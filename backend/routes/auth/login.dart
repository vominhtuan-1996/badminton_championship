import 'package:dart_frog/dart_frog.dart';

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

    return Response.json(
      statusCode: 200,
      body: {
        'message': 'Login endpoint is ready',
        'email': email,
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Server error: ${e.toString()}'},
    );
  }
}
