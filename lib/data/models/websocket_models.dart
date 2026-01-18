import 'dart:convert';
import 'command_models.dart';

/// Available message types from WebSocket server
enum WssMessageType {
  newChallenge('NEW_CHALLENGE'),
  authenticationSuccess('AUTHENTIFICATION_SUCCESS'),
  command('COMMAND'),
  notify('NOTIFY');

  final String value;

  const WssMessageType(this.value);

  static WssMessageType fromString(String value) {
    return values.firstWhere(
      (e) => e.value == value,
      orElse: () => notify,
    );
  }
}

/// Response from server for a command execution
class OutControlPanelWSMessage {
  final bool succes; // ⚠️ Note: "succes" not "success" (server spelling)
  final ControlPanelWSMessage? data;
  final String? error;

  OutControlPanelWSMessage({
    required this.succes,
    this.data,
    this.error,
  });

  factory OutControlPanelWSMessage.fromJson(Map<String, dynamic> json) {
    return OutControlPanelWSMessage(
      succes: json['succes'] as bool? ?? false,
      data: json['data'] != null
          ? ControlPanelWSMessage.fromJson(json['data'])
          : null,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'succes': succes,
        'data': data?.toJson(),
        'error': error,
      };
}

/// Server notification message
class Notification {
  final String message;

  Notification({required this.message});

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(message: json['message'] as String? ?? '');
  }

  Map<String, dynamic> toJson() => {'message': message};
}

/// Complete WebSocket message from server
class WsPayloadMessage {
  final WssMessageType type;
  final dynamic data; // OutControlPanelWSMessage or Notification or other

  WsPayloadMessage({
    required this.type,
    required this.data,
  });

  factory WsPayloadMessage.fromJson(Map<String, dynamic> json) {
    final typeStr = json['type'] as String? ?? '';
    final type = WssMessageType.fromString(typeStr);

    dynamic data;
    if (type == WssMessageType.command) {
      data = OutControlPanelWSMessage.fromJson(json['data'] ?? {});
    } else if (type == WssMessageType.notify) {
      data = Notification.fromJson(json['data'] ?? {});
    } else {
      data = json['data'];
    }

    return WsPayloadMessage(type: type, data: data);
  }

  factory WsPayloadMessage.fromJsonString(String jsonString) {
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return WsPayloadMessage.fromJson(json);
    } catch (e) {
      // Fallback for malformed JSON
      return WsPayloadMessage(
        type: WssMessageType.notify,
        data: Notification(message: 'Erreur de décodage du message'),
      );
    }
  }

  Map<String, dynamic> toJson() => {
        'type': type.value,
        'data': data is OutControlPanelWSMessage
            ? data.toJson()
            : data is Notification
                ? data.toJson()
                : data,
      };
}
