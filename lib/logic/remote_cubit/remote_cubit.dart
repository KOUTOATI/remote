import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/command_models.dart';
import '../../data/models/websocket_models.dart';
import '../../data/repositories/websocket_repository.dart';

/// States for remote control
abstract class RemoteState extends Equatable {
  const RemoteState();

  @override
  List<Object?> get props => [];
}

class RemoteInitial extends RemoteState {
  const RemoteInitial();
}

class RemoteConnecting extends RemoteState {
  const RemoteConnecting();
}

class RemoteConnected extends RemoteState {
  const RemoteConnected();
}

class RemoteDisconnected extends RemoteState {
  const RemoteDisconnected();
}

class RemoteSendingCommand extends RemoteState {
  final AvailableCommand command;

  const RemoteSendingCommand(this.command);

  @override
  List<Object?> get props => [command];
}

class RemoteCommandSuccess extends RemoteState {
  final AvailableCommand command;
  final OutControlPanelWSMessage response;

  const RemoteCommandSuccess(this.command, this.response);

  @override
  List<Object?> get props => [command, response];
}

class RemoteCommandFailure extends RemoteState {
  final String message;
  final String? code;

  const RemoteCommandFailure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

class RemoteError extends RemoteState {
  final String message;
  final String? code;

  const RemoteError({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

class RemoteNotification extends RemoteState {
  final String message;

  const RemoteNotification(this.message);

  @override
  List<Object?> get props => [message];
}

/// Cubit for managing remote control state
class RemoteCubit extends Cubit<RemoteState> {
  final WebSocketRepository webSocketRepository;

  RemoteCubit({required this.webSocketRepository})
      : super(const RemoteInitial());

  /// Initialize WebSocket connection
  Future<void> initialize(String deviceToken) async {
    emit(const RemoteConnecting());

    final result = await webSocketRepository.initialize(
      deviceToken: deviceToken,
      onMessage: _handleMessage,
      onStateChange: _handleStateChange,
      onError: _handleError,
    );

    result.fold(
      (failure) {
        emit(RemoteError(
          message: failure.message,
          code: failure.code,
        ));
      },
      (_) {
        // Connection started, wait for connection confirmation
      },
    );
  }

  /// Send a remote control command
  Future<void> sendCommand(AvailableCommand command) async {
    emit(RemoteSendingCommand(command));

    final result = webSocketRepository.sendCommand(command);

    result.fold(
      (failure) {
        emit(RemoteCommandFailure(
          message: failure.message,
          code: failure.code,
        ));
      },
      (_) {
        // Message sent, wait for response from WebSocket
      },
    );
  }

  /// Send text to type on remote device
  Future<void> sendText(String text) async {
    final result = webSocketRepository.sendText(text);

    result.fold(
      (failure) {
        emit(RemoteError(
          message: failure.message,
          code: failure.code,
        ));
      },
      (_) {
        // Text sent
      },
    );
  }

  /// Disconnect from remote
  Future<void> disconnect() async {
    final result = await webSocketRepository.disconnect();

    result.fold(
      (failure) {
        emit(RemoteError(
          message: failure.message,
          code: failure.code,
        ));
      },
      (_) {
        emit(const RemoteDisconnected());
      },
    );
  }

  /// Handle incoming WebSocket message
  void _handleMessage(WsPayloadMessage message) {
    switch (message.type) {
      case WssMessageType.command:
        if (message.data is OutControlPanelWSMessage) {
          final response = message.data as OutControlPanelWSMessage;
          if (response.succes) {
            // Get the command from response if available
            if (response.data?.payload?.command != null) {
              emit(RemoteCommandSuccess(
                response.data!.payload!.command!,
                response,
              ));
            }
          } else {
            emit(RemoteCommandFailure(
              message: response.error ?? 'Erreur inconnue',
              code: 'COMMAND_FAILED',
            ));
          }
        }
        break;
      case WssMessageType.notify:
        if (message.data is Notification) {
          final notification = message.data as Notification;
          emit(RemoteNotification(notification.message));
        }
        break;
      case WssMessageType.authenticationSuccess:
        emit(const RemoteConnected());
        break;
      default:
        break;
    }
  }

  /// Handle WebSocket connection state change
  void _handleStateChange(bool isConnected) {
    if (isConnected) {
      emit(const RemoteConnected());
    } else {
      emit(const RemoteDisconnected());
    }
  }

  /// Handle WebSocket error
  void _handleError(String error) {
    emit(RemoteError(
      message: error,
      code: 'WS_ERROR',
    ));
  }

  /// Check if currently connected
  bool get isConnected => webSocketRepository.isConnected;
}
