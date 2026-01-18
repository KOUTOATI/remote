import 'package:equatable/equatable.dart';

/// Failure representation for error handling
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

/// Network failure
class NetworkFailure extends Failure {
  const NetworkFailure({
    required String message,
    String? code,
  }) : super(message: message, code: code);
}

/// Server failure
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({
    required String message,
    String? code,
    this.statusCode,
  }) : super(message: message, code: code);

  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// Authentication failure
class AuthFailure extends Failure {
  final String? authCode;

  const AuthFailure({
    required String message,
    String? code,
    this.authCode,
  }) : super(message: message, code: code);

  @override
  List<Object?> get props => [...super.props, authCode];
}

/// WebSocket failure
class WebSocketFailure extends Failure {
  final bool isConnectionError;
  final bool isTimeout;

  const WebSocketFailure({
    required String message,
    String? code,
    this.isConnectionError = false,
    this.isTimeout = false,
  }) : super(message: message, code: code);

  @override
  List<Object?> get props => [...super.props, isConnectionError, isTimeout];
}

/// Cache/Storage failure
class CacheFailure extends Failure {
  const CacheFailure({
    required String message,
    String? code,
  }) : super(message: message, code: code);
}

/// Validation failure
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure({
    required String message,
    String? code,
    this.fieldErrors,
  }) : super(message: message, code: code);

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

/// Unknown failure
class UnknownFailure extends Failure {
  const UnknownFailure({
    required String message,
    String? code,
  }) : super(message: message, code: code);
}
