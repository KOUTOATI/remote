import 'dart:async';
import 'dart:io';
import '../../core/constants/api_endpoints.dart';
import '../../core/errors/exceptions.dart';
import '../models/command_models.dart';
import '../models/websocket_models.dart';

/// Callback types for WebSocket events
typedef OnMessageReceived = void Function(WsPayloadMessage message);
typedef OnConnectionStateChanged = void Function(bool isConnected);
typedef OnError = void Function(String error);

/// Provider for WebSocket communication
class WebSocketProvider {
  late WebSocket _webSocket;
  bool _isConnected = false;
  late String _deviceToken;
  late OnMessageReceived _onMessage;
  late OnConnectionStateChanged _onConnectionChanged;
  late OnError _onError;

  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const Duration _reconnectDelay = Duration(seconds: 3);

  StreamSubscription? _webSocketSubscription;

  bool get isConnected => _isConnected;

  /// Initialize WebSocket with callbacks
  Future<void> initialize({
    required String deviceToken,
    required OnMessageReceived onMessage,
    required OnConnectionStateChanged onConnectionChanged,
    required OnError onError,
  }) async {
    _deviceToken = deviceToken;
    _onMessage = onMessage;
    _onConnectionChanged = onConnectionChanged;
    _onError = onError;

    await connect();
  }

  /// Connect to WebSocket
  Future<void> connect() async {
    try {
      if (_isConnected) {
        return;
      }

      final wsUrl = ApiEndpoints.getControlPanelWsUrl(_deviceToken);

      _webSocket = await WebSocket.connect(
        wsUrl,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('WebSocket connection timeout');
        },
      );

      _isConnected = true;
      _reconnectAttempts = 0;
      _onConnectionChanged(true);

      // Listen to messages
      _webSocketSubscription = _webSocket.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDone,
      );
    } on TimeoutException catch (e) {
      _handleConnectionError(
        WebSocketException(
          message: 'Délai d\'attente de connexion WebSocket dépassé',
          code: 'WS_TIMEOUT',
          isTimeout: true,
          originalException: e,
        ),
      );
    } on SocketException catch (e) {
      _handleConnectionError(
        WebSocketException(
          message: 'Erreur de connexion WebSocket',
          code: 'WS_CONNECTION_ERROR',
          isConnectionError: true,
          originalException: e,
        ),
      );
    } catch (e) {
      _handleConnectionError(
        WebSocketException(
          message: 'Erreur WebSocket: $e',
          code: 'WS_ERROR',
          originalException: e,
        ),
      );
    }
  }

  /// Send a command message
  void sendCommand(AvailableCommand command) {
    if (!_isConnected) {
      _onError('WebSocket non connecté');
      return;
    }

    try {
      final message = ControlPanelWSMessage(
        messageType: AvailableMessageTypes.command,
        payload: PayloadFormat(command: command),
      );
      _webSocket.add(message.toJsonString());
    } catch (e) {
      _onError('Erreur lors de l\'envoi de la commande: $e');
    }
  }

  /// Send text to type
  void sendText(String text) {
    if (!_isConnected) {
      _onError('WebSocket non connecté');
      return;
    }

    try {
      final message = ControlPanelWSMessage(
        messageType: AvailableMessageTypes.typing,
        payload: PayloadFormat(textToType: text),
      );
      _webSocket.add(message.toJsonString());
    } catch (e) {
      _onError('Erreur lors de l\'envoi du texte: $e');
    }
  }

  /// Disconnect gracefully
  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _webSocketSubscription?.cancel();

    if (_isConnected) {
      try {
        // Send disconnect message
        final message = ControlPanelWSMessage(
          messageType: AvailableMessageTypes.disconnect,
          payload: null,
        );
        _webSocket.add(message.toJsonString());

        // Wait a bit for message to be sent
        await Future.delayed(const Duration(milliseconds: 100));

        // Close connection
        await _webSocket.close();
      } catch (e) {
        // Ignore errors during disconnect
      }
    }

    _isConnected = false;
    _onConnectionChanged(false);
  }

  /// Handle incoming message
  void _handleMessage(dynamic message) {
    try {
      if (message is String) {
        final wsMessage = WsPayloadMessage.fromJsonString(message);
        _onMessage(wsMessage);
      }
    } catch (e) {
      _onError('Erreur de décodage du message: $e');
    }
  }

  /// Handle WebSocket error
  void _handleError(dynamic error) {
    _isConnected = false;
    _onConnectionChanged(false);

    String errorMessage = 'Erreur WebSocket: $error';
    if (error is SocketException) {
      errorMessage = 'Erreur de connexion WebSocket';
    }

    _onError(errorMessage);
    _attemptReconnect();
  }

  /// Handle WebSocket closure
  void _handleDone() {
    _isConnected = false;
    _onConnectionChanged(false);
    _attemptReconnect();
  }

  /// Handle connection error
  void _handleConnectionError(WebSocketException exception) {
    _isConnected = false;
    _onConnectionChanged(false);
    _onError(exception.message);

    if (!exception.isTimeout) {
      _attemptReconnect();
    }
  }

  /// Attempt to reconnect with exponential backoff
  void _attemptReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      _onError(
          'Impossible de se reconnecter après $_maxReconnectAttempts tentatives');
      return;
    }

    _reconnectAttempts++;
    _onError(
        'Tentative de reconnexion $_reconnectAttempts/$_maxReconnectAttempts');

    _reconnectTimer = Timer(
      Duration(seconds: _reconnectDelay.inSeconds * _reconnectAttempts),
      connect,
    );
  }

  /// Dispose resources
  Future<void> dispose() async {
    await disconnect();
    await _webSocketSubscription?.cancel();
  }
}
