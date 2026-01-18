import 'dart:convert';

/// Available commands for remote control
enum AvailableCommand {
  // Navigation
  up('UP'),
  down('DOWN'),
  left('LEFT'),
  right('RIGHT'),
  enter('ENTER'),

  // Media/Sound
  mute('MUTE'),
  volumeUp('VOLUME_UP'),
  volumeDown('VOLUME_DOWN'),

  // Keyboard
  copy('COPY'),
  paste('PASTE'),
  selectAll('SELECT_ALL'),
  altTab('ALT_TAB'),

  // Presentation
  startPresentation('START_PRESENTATION'),
  endPresentation('END_PRESENTATION');

  final String value;

  const AvailableCommand(this.value);

  /// Get command from string value
  static AvailableCommand? fromString(String value) {
    try {
      return AvailableCommand.values.firstWhere((e) => e.value == value);
    } catch (_) {
      return null;
    }
  }
}

/// Message payload format for WebSocket
class PayloadFormat {
  final AvailableCommand? command;
  final String? textToType;
  final String? message;

  PayloadFormat({
    this.command,
    this.textToType,
    this.message,
  });

  Map<String, dynamic> toJson() => {
        'command': command?.value,
        'text_to_type': textToType,
        'message': message,
      };

  factory PayloadFormat.fromJson(Map<String, dynamic> json) {
    return PayloadFormat(
      command: json['command'] != null
          ? AvailableCommand.fromString(json['command'] as String)
          : null,
      textToType: json['text_to_type'] as String?,
      message: json['message'] as String?,
    );
  }
}

/// Available message types for WebSocket communication
enum AvailableMessageTypes {
  command,
  typing,
  disconnect,
  statusUpdate;

  String toJson() => name;

  static AvailableMessageTypes? fromString(String value) {
    try {
      return AvailableMessageTypes.values.firstWhere((e) => e.name == value);
    } catch (_) {
      return null;
    }
  }
}

/// WebSocket message from client to server
class ControlPanelWSMessage {
  final AvailableMessageTypes messageType;
  final PayloadFormat? payload;

  ControlPanelWSMessage({
    required this.messageType,
    this.payload,
  });

  /// Serialize to JSON string for transmission
  String toJsonString() => jsonEncode({
        'message_type': messageType.name,
        'payload': payload?.toJson(),
      });

  Map<String, dynamic> toJson() => {
        'message_type': messageType.name,
        'payload': payload?.toJson(),
      };

  factory ControlPanelWSMessage.fromJson(Map<String, dynamic> json) {
    return ControlPanelWSMessage(
      messageType: AvailableMessageTypes.values.firstWhere(
        (e) => e.name == json['message_type'],
        orElse: () => AvailableMessageTypes.disconnect,
      ),
      payload: json['payload'] != null
          ? PayloadFormat.fromJson(json['payload'])
          : null,
    );
  }
}
