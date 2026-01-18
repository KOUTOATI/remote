import 'package:dartz/dartz.dart';
import '../../core/errors/failure.dart';
import '../../core/errors/exceptions.dart';
import '../models/auth_models.dart';
import '../providers/auth_provider.dart';

/// Repository interface for authentication
abstract class IAuthRepository {
  Future<Either<Failure, VerifyAuthResponse>> verifyAuth(
    VerifyAuthRequest request,
  );
}

/// Implementation of IAuthRepository
class AuthRepository implements IAuthRepository {
  final AuthProvider authProvider;

  AuthRepository({required this.authProvider});

  @override
  Future<Either<Failure, VerifyAuthResponse>> verifyAuth(
    VerifyAuthRequest request,
  ) async {
    try {
      final response = await authProvider.verifyAuth(request);
      return Right(response);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(
        message: e.message,
        code: e.code,
        fieldErrors: e.fieldErrors,
      ));
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        code: e.code,
        statusCode: e.statusCode,
      ));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(
        message: e.message,
        code: e.code,
      ));
    } on AuthException catch (e) {
      return Left(AuthFailure(
        message: e.message,
        code: e.authCode ?? e.code,
      ));
    } catch (e) {
      return Left(UnknownFailure(
        message: 'Erreur inconnue: $e',
        code: 'UNKNOWN_ERROR',
      ));
    }
  }
}
