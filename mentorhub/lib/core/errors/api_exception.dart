/// Base class for all errors thrown by the API layer.
abstract class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, DNS failure, timeout, etc.
class NetworkException extends ApiException {
  const NetworkException([super.message = 'No internet connection.']);
}

/// Response could not be parsed or has an unexpected shape/status.
class BadResponseException extends ApiException {
  const BadResponseException([super.message = 'Unexpected server response.']);
}

/// HTTP 401.
class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Please sign in again.']);
}

/// HTTP 404.
class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found.']);
}

/// HTTP 5xx.
class ServerException extends ApiException {
  final int statusCode;
  const ServerException(this.statusCode)
      : super('Server error ($statusCode). Try again later.');
}