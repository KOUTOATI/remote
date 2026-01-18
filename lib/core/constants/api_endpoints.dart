import '../services/config_service.dart';

/// API Endpoints constants
class ApiEndpoints {
  // Auth endpoints
  static const String authVerify = '/auth/verify';

  // WebSocket endpoints
  static const String controlPanelWs = '/ws/control-panel';

  // Full URLs (utilisent la configuration runtime)
  static String getVerifyAuthUrl() => '${ConfigService.instance.baseUrl}$authVerify';

  static String getControlPanelWsUrl(String deviceToken) {
    final base = ConfigService.instance.baseUrl;
    final wsBase = base.replaceFirst(RegExp(r'^http'), 'ws');
    return '$wsBase$controlPanelWs?device_token=$deviceToken';
  }
}
