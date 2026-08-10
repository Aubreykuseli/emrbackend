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

class ConflictException extends NetworkException {
  /// The `details` object from the 409 error envelope — for a sync
  /// conflict this is `{ serverVersion, yourVersion, serverState }` (see
  /// updatePatient's ConflictError.details in patients.controller.js).
  /// The sync engine stashes this verbatim so the Conflict Resolution
  /// screen can show "server's version" without a second round-trip.
  final Map<String, dynamic>? details;

  ConflictException({
    String message = 'This record was changed by someone else.',
    this.details,
    String? code,
    dynamic originalException,
  }) : super(
    message: message,
    code: code,
    originalException: originalException,
  );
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

/// ADDED (2FA build-out): thrown by AuthRepositoryImpl.login() instead of
/// returning a LoginResponse when the account has MFA enabled. Deliberately
/// NOT a subclass of NetworkException/LoginResponse — this is a distinct,
/// expected control-flow outcome (password was correct; a second factor is
/// still needed), not a failure. Carries the short-lived mfaPendingToken
/// the server issued, which is the only thing that can be exchanged (via
/// /mfa/validate) for real, usable tokens — see mfa.controller.js's
/// validateMFAToken. No real access/refresh token exists yet at this
/// point, and none is stored locally until that exchange succeeds.
class MfaRequiredException implements Exception {
  final String mfaPendingToken;
  final String email;

  MfaRequiredException({required this.mfaPendingToken, required this.email});
}

