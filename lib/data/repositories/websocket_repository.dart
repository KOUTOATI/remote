import 'package:dartz/dartz.dart';
import '../../core/errors/failure.dart';
import '../../core/errors/exceptions.dart';
import '../models/command_models.dart';
import '../models/websocket_models.dart';
import '../providers/websocket_provider.dart';

/// Callbacks for WebSocket repository
typedef OnWebSocketMessage = void Function(WsPayloadMessage message);
typedef OnWebSocketStateChange = void Function(bool isConnected);
typedef OnWebSocketError = void Function(String error);

/// Repository interface for WebSocket
abstract class IWebSocketRepository {
  Future<Either<Failure, void>> initialize({
    required String deviceToken,
    required OnWebSocketMessage onMessage,
    required OnWebSocketStateChange onStateChange,
    required OnWebSocketError onError,
  });

  Either<Failure, void> sendCommand(AvailableCommand command);
  Either<Failure, void> sendText(String text);
  Future<Either<Failure, void>> disconnect();
  bool get isConnected;
}

/// Implementation of IWebSocketRepository
class WebSocketRepository implements IWebSocketRepository {
  final WebSocketProvider webSocketProvider;

  WebSocketRepository({required this.webSocketProvider});

  @override
  Future<Either<Failure, void>> initialize({
    required String deviceToken,
    required OnWebSocketMessage onMessage,
    required OnWebSocketStateChange onStateChange,
    required OnWebSocketError onError,
  }) async {
    try {
      await webSocketProvider.initialize(
        deviceToken: deviceToken,
        onMessage: onMessage,
        onConnectionChanged: onStateChange,
        onError: onError,
      );
      return const Right(null);
    } on WebSocketException catch (e) {
      return Left(WebSocketFailure(
        message: e.message,
        code: e.code,
        isConnectionError: e.isConnectionError,
        isTimeout: e.isTimeout,
      ));
    } catch (e) {
      return Left(UnknownFailure(
        message: 'Erreur WebSocket: $e',
        code: 'WS_INIT_ERROR',
      ));
    }
  }

  @override
  Either<Failure, void> sendCommand(AvailableCommand command) {
    try {
      if (!webSocketProvider.isConnected) {
        return Left(WebSocketFailure(
          message: 'WebSocket non connecté',
          code: 'WS_NOT_CONNECTED',
          isConnectionError: true,
        ));
      }
      webSocketProvider.sendCommand(command);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(
        message: 'Erreur lors de l\'envoi de la commande: $e',
        code: 'SEND_COMMAND_ERROR',
      ));
    }
  }

  @override
  Either<Failure, void> sendText(String text) {
    try {
      if (!webSocketProvider.isConnected) {
        return Left(WebSocketFailure(
          message: 'WebSocket non connecté',
          code: 'WS_NOT_CONNECTED',
          isConnectionError: true,
        ));
      }
      webSocketProvider.sendText(text);
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(
        message: 'Erreur lors de l\'envoi du texte: $e',
        code: 'SEND_TEXT_ERROR',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
    try {
      await webSocketProvider.disconnect();
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(
        message: 'Erreur lors de la déconnexion: $e',
        code: 'DISCONNECT_ERROR',
      ));
    }
  }

  @override
  bool get isConnected => webSocketProvider.isConnected;
}
