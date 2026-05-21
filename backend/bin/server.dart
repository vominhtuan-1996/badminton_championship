import 'dart:io';
import 'package:dart_frog/dart_frog.dart';

void main() async {
  _loadEnvironment();
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final environment = Platform.environment['ENVIRONMENT'] ?? 'development';

  await serve(
    _router,
    InternetAddress.anyIPv4,
    port,
  );

  print('🎾 [${environment.toUpperCase()}] Server running at http://localhost:$port');
}

void _loadEnvironment() {
  final envFile = File('.env');
  if (!envFile.existsSync()) {
    print('⚠️ .env file not found, using system environment variables');
    return;
  }

  final lines = envFile.readAsLinesSync();
  for (final line in lines) {
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split('=');
    if (parts.length == 2) {
      final key = parts[0].trim();
      final value = parts[1].trim();
      if (!Platform.environment.containsKey(key)) {
        Platform.environment[key] = value;
      }
    }
  }
}

var _router = Router()
  ..get('/', (RequestContext context) {
    return Response.json(body: {
      'status': 'ok',
      'environment': Platform.environment['ENVIRONMENT'] ?? 'unknown',
    });
  });
