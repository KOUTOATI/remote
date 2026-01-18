import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../models/auth_models.dart';

/// Provider for authentication API calls
class AuthProvider {
  final http.Client httpClient;

  AuthProvider({http.Client? httpClient})
      : httpClient = httpClient ?? http.Client();

  /// Call POST /auth/verify with challenge_id or pin
  Future<VerifyAuthResponse> verifyAuth(VerifyAuthRequest request) async {
    if (!request.isValid()) {
      throw ValidationException(
        message: 'challenge_id ou pin doit être fourni',
        code: 'INVALID_REQUEST',
      );
    }

    try {
      final response = await httpClient
          .post(
        Uri.parse(ApiEndpoints.getVerifyAuthUrl()),
        headers: {
          'Content-Type': 'application/json',
        },
        body: request.toJsonString(),
      )
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Délai d\'attente dépassé');
        },
      );

      // Handle different status codes
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        final apiResponse = ApiBaseResponse<VerifyAuthResponse>.fromJson(
          jsonData,
          (json) => VerifyAuthResponse.fromJson(json as Map<String, dynamic>),
        );

        if (apiResponse.ok && apiResponse.result != null) {
          return apiResponse.result!;
        } else {
          throw AuthException(
            message: apiResponse.error ?? 'Erreur d\'authentification',
            code: 'AUTH_FAILED',
            authCode: apiResponse.error,
          );
        }
      } else if (response.statusCode == 400) {
        // Bad request - usually validation error
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ServerException(
          message: jsonData['error'] as String? ?? 'Requête invalide',
          code: 'BAD_REQUEST',
        );
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        // Unauthorized
        throw AuthException(
          message: 'Non autorisé',
          code: 'UNAUTHORIZED',
        );
      } else if (response.statusCode >= 500) {
        // Server error
        throw ServerException(
          message: 'Erreur serveur',
          code: 'SERVER_ERROR',
        );
      } else {
        throw ServerException(
          message: 'Erreur HTTP ${response.statusCode}',
          code: 'HTTP_ERROR',
        );
      }
    } on AppException {
      rethrow;
    } on TimeoutException catch (e) {
      throw NetworkException(
        message: 'Délai d\'attente dépassé',
        code: 'TIMEOUT',
        originalException: e,
      );
    } catch (e) {
      throw NetworkException(
        message: 'Erreur de connexion réseau',
        code: 'NETWORK_ERROR',
        originalException: e,
      );
    }
  }
}
