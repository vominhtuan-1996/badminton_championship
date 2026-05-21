class ApiException implements Exception {
  final String message;
  final String? code;
  final int statusCode;

  ApiException({
    required this.message,
    this.code,
    this.statusCode = 500,
  });

  @override
  String toString() => message;
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({String message = 'Unauthorized'})
      : super(message: message, code: 'UNAUTHORIZED', statusCode: 401);
}

class BadRequestException extends ApiException {
  BadRequestException({required String message})
      : super(message: message, code: 'BAD_REQUEST', statusCode: 400);
}

class NotFoundException extends ApiException {
  NotFoundException({String message = 'Not found'})
      : super(message: message, code: 'NOT_FOUND', statusCode: 404);
}
