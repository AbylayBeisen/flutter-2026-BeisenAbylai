sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection']);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

class ServerException extends ApiException {
  const ServerException(this.status, [super.message = 'Server error']);

  final int status;
}

class BadResponseException extends ApiException {
  const BadResponseException([super.message = 'Bad response']);
}