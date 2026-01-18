import 'dart:convert';

// --- Authentification ---
class VerifyAuthResponse {
  final String deviceToken;
  VerifyAuthResponse({required this.deviceToken});

  factory VerifyAuthResponse.fromJson(Map<String, dynamic> json) {
    return VerifyAuthResponse(deviceToken: json['device_token']);
  }
}

// --- Envoi de commandes ---
enum AvailableCommand {
  up('UP'), down('DOWN'), left('LEFT'), right('RIGHT'), 
  startPresentation('START_PRESENTATION'), endPresentation('END_PRESENTATION');
  final String value;
  const AvailableCommand(this.value);
}

class ControlPanelWSMessage {
  final String messageType;
  final AvailableCommand? command;

  ControlPanelWSMessage({required this.messageType, this.command});

  String toJsonString() => jsonEncode({
    'message_type': messageType,
    'payload': {'command': command?.value}
  });
}

// --- Réception du serveur ---
class WsPayloadMessage {
  final String type;
  final bool succes;
  final String? error;

  WsPayloadMessage({required this.type, required this.succes, this.error});

  factory WsPayloadMessage.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return WsPayloadMessage(
      type: json['type'] ?? 'NOTIFY',
      succes: data['succes'] ?? false,
      error: data['error'],
    );
  }
}