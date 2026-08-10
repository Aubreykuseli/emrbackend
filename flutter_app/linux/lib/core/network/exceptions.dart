/// Custom exceptions for network and API operations
class NetworkException implements Exception {
  final String message;
  final String? code;
  final dynamic originalException;

  NetworkException({
    required this.message,
    this.code,
    this.originalException,
  });

  @override
  String toString() => 'NetworkException: $message${code != null ? ' (Code: $code)' : ''}';
}

class UnauthorizedException extends NetworkException {
  UnauthorizedException({
    String message = 'Unauthorized. Please login again.',
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );
}

class ForbiddenException extends NetworkException {
  ForbiddenException({
    String message = 'You do not have permission to perform this action.',
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );
}

class NotFoundException extends NetworkException {
  NotFoundException({
    String message = 'Resource not found.',
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );
}

class ValidationException extends NetworkException {
  final Map<String, dynamic>? errors;

  ValidationException({
    String message = 'Validation failed. Please check your input.',
    this.errors,
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );

  @override
  String toString() {
    if (errors != null && errors!.isNotEmpty) {
      final errorList = errors!.entries.map((e) => '${e.key}: ${e.value}').join(', ');
      return 'ValidationException: $errorList';
    }
    return 'ValidationException: $message';
  }
}

class ServerException extends NetworkException {
  ServerException({
    String message = 'Server error. Please try again later.',
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );
}

class TimeoutException extends NetworkException {
  TimeoutException({
    String message = 'Request timed out. Please try again.',
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );
}

class ConnectivityException extends NetworkException {
  ConnectivityException({
    String message = 'No internet connection. Please check your connection.',
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );
}

class CacheException extends NetworkException {
  CacheException({
    String message = 'Cache error.',
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );
}
