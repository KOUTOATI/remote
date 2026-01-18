import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/errors/failure.dart';
import '../../data/models/auth_models.dart';
import '../../data/repositories/auth_repository.dart';

/// States for authentication
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  final VerifyAuthResponse response;

  const AuthSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class AuthFailureState extends AuthState {
  final String message;
  final String? code;
  final AuthErrorCode? errorCode;

  const AuthFailureState({
    required this.message,
    this.code,
    this.errorCode,
  });

  @override
  List<Object?> get props => [message, code, errorCode];
}

/// Cubit for managing authentication state
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  AuthCubit({required this.authRepository}) : super(const AuthInitial());

  /// Verify authentication with challenge ID or PIN
  Future<void> verifyAuth({
    String? challengeId,
    String? pin,
  }) async {
    if (challengeId == null && pin == null) {
      emit(const AuthFailureState(
        message: 'challenge_id ou pin doit être fourni',
        code: 'INVALID_INPUT',
      ));
      return;
    }

    if (pin != null) {
      // Validate PIN format
      if (!_isValidPin(pin)) {
        emit(const AuthFailureState(
          message: 'Le PIN doit être composé de 6 chiffres',
          code: 'INVALID_PIN_FORMAT',
        ));
        return;
      }
    }

    emit(const AuthLoading());

    final request = VerifyAuthRequest(
      challengeId: challengeId,
      pin: pin,
    );

    final result = await authRepository.verifyAuth(request);

    result.fold(
      (failure) {
        // Parse error code from failure message if it's AuthFailure (from failure.dart)
        AuthErrorCode? errorCode;
        if (failure is AuthFailure && failure.authCode != null) {
          errorCode = parseAuthErrorCode(failure.authCode!);
        }

        emit(AuthFailureState(
          message: failure.message,
          code: failure.code,
          errorCode: errorCode,
        ));
      },
      (response) {
        emit(AuthSuccess(response));
      },
    );
  }

  /// Validate PIN format (6 digits)
  bool _isValidPin(String pin) {
    return RegExp(r'^\d{6}$').hasMatch(pin);
  }

  /// Reset to initial state
  void reset() {
    emit(const AuthInitial());
  }
}
