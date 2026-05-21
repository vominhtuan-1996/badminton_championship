import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  return Response.json(
    statusCode: 200,
    body: {
      'message': 'Players endpoint',
      'method': context.request.method,
    },
  );
}
