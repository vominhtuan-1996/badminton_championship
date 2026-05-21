import 'dart:io';
import 'package:dart_frog/dart_frog.dart';

void main() async {
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  await serve(
    _router,
    InternetAddress.anyIPv4,
    port,
  );

  print('🎾 Server running at http://localhost:$port');
}

var _router = Router()
  ..get('/', (RequestContext context) {
    return Response.json(body: {'status': 'ok'});
  });
