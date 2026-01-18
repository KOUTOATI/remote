import 'dart:convert';

/// Request model for authentication verification
class VerifyAuthRequest {
  final String? challengeId;
  final String? pin;

  VerifyAuthRequest({
    this.challengeId,
    this.pin,
  });

  /// Validate that at least one field is provided
  bool isValid() {
    return (challengeId != null && challengeId!.isNotEmpty) ||
        (pin != null && pin!.isNotEmpty);
  }

  Map<String, dynamic> toJson() => {
        'challenge_id': challengeId,
        'pin': pin,
      };

  String toJsonString() => jsonEncode(toJson());
}

/// Response model for authentication verification
class VerifyAuthResponse {
  final String deviceId;
  final String deviceToken;
  final String sessionToken;
  final DateTime sessionExpiresAt;

  VerifyAuthResponse({
    required this.deviceId,
    required this.deviceToken,
    required this.sessionToken,
    required this.sessionExpiresAt,
  });

  factory VerifyAuthResponse.fromJson(Map<String, dynamic> json) {
    return VerifyAuthResponse(
      deviceId: json['device_id'] as String,
      deviceToken: json['device_token'] as String,
      sessionToken: json['session_token'] as String,
      sessionExpiresAt: DateTime.parse(json['session_expires_at'] as String),
    );
  }

  /// Check if the session token has expired
  bool isExpired() => DateTime.now().isAfter(sessionExpiresAt);

  Map<String, dynamic> toJson() => {
        'device_id': deviceId,
        'device_token': deviceToken,
        'session_token': sessionToken,
        'session_expires_at': sessionExpiresAt.toIso8601String(),
      };
}

/// Generic API response wrapper
class ApiBaseResponse<T> {
  final bool ok;
  final T? result;
  final String? error;

  ApiBaseResponse({
    required this.ok,
    this.result,
    this.error,
  });

  factory ApiBaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    return ApiBaseResponse(
      ok: json['ok'] as bool? ?? false,
      result: json['ok'] == true && json['result'] != null
          ? fromJsonT(json['result'])
          : null,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'ok': ok,
        'result': result,
        'error': error,
      };
}

/// Authentication error codes from server
enum AuthErrorCode {
  challengeUsed,
  unexistChallenge,
  invalidPin,
  unfoundPin,
  blockedPin,
  challengeTimeOut,
  unknownError,
}

/// Parse authentication error from server message
AuthErrorCode parseAuthErrorCode(String errorMessage) {
  if (errorMessage.contains('CHALLENGE_USED'))
    return AuthErrorCode.challengeUsed;
  if (errorMessage.contains('UNEXIST_CHALLENGE'))
    return AuthErrorCode.unexistChallenge;
  if (errorMessage.contains('INVALID_PIN')) return AuthErrorCode.invalidPin;
  if (errorMessage.contains('UNFOUND_PIN')) return AuthErrorCode.unfoundPin;
  if (errorMessage.contains('BLOCKED_PIN')) return AuthErrorCode.blockedPin;
  if (errorMessage.contains('CHALLENGE_TIME_OUT'))
    return AuthErrorCode.challengeTimeOut;
  return AuthErrorCode.unknownError;
}
