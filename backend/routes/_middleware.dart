import 'package:dart_frog/dart_frog.dart';
import '../lib/core/middleware/cors_middleware.dart';

Handler middleware(Handler handler) => corsMiddleware()(handler);
