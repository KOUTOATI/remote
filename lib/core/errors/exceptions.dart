/// Custom exception classes
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalException;

  AppException({
    required this.message,
    this.code,
    this.originalException,
  });

  @override
  String toString() => message;
}

/// Network related exceptions
class NetworkException extends AppException {
  NetworkException({
    required String message,
    String? code,
    dynamic originalException,
  }) : super(
          message: message,
          code: code,
          originalException: originalException,
        );
}

/// Server/API exceptions
class ServerException extends AppException {
  final int? statusCode;

  ServerException({
    required String message,
    String? code,
    this.statusCode,
    dynamic originalException,
  }) : super(
          message: message,
          code: code,
          originalException: originalException,
        );
}

/// Authentication exceptions
class AuthException extends AppException {
  final String? authCode;

  AuthException({
    required String message,
    String? code,
    this.authCode,
    dynamic originalException,
  }) : super(
          message: message,
          code: code,
          originalException: originalException,
        );
}

/// WebSocket exceptions
class WebSocketException extends AppException {
  final bool isConnectionError;
  final bool isTimeout;

  WebSocketException({
    required String message,
    String? code,
    this.isConnectionError = false,
    this.isTimeout = false,
    dynamic originalException,
  }) : super(
          message: message,
          code: code,
          originalException: originalException,
        );
}

/// Cache/Storage exceptions
class CacheException extends AppException {
  CacheException({
    required String message,
    String? code,
    dynamic originalException,
  }) : super(
          message: message,
          code: code,
          originalException: originalException,
        );
}

/// Validation exceptions
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  ValidationException({
    required String message,
    String? code,
    this.fieldErrors,
    dynamic originalException,
  }) : super(
          message: message,
          code: code,
          originalException: originalException,
        );
}
