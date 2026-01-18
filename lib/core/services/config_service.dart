import 'package:shared_preferences/shared_preferences.dart';

/// Service de configuration global (singleton).
/// Permet de stocker et récupérer l'URL de base du serveur.
class ConfigService {
  static const _baseUrlKey = 'base_url';

  ConfigService._internal();
  static final ConfigService instance = ConfigService._internal();

  String _baseUrl = 'http://localhost:8000';

  /// Doit être appelé au démarrage de l'app (optionnel).
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(_baseUrlKey);
    if (url != null && url.isNotEmpty) {
      _baseUrl = url;
    }
  }

  String get baseUrl => _baseUrl;

  /// Enregistre l'URL de base. Si l'utilisateur fournit seulement une adresse
  /// IP/host sans schéma, `http://` sera préfixé.
  Future<void> setBaseUrl(String input) async {
    var url = input.trim();
    if (url.isEmpty) return;

    // Si l'utilisateur entre une IP ou host sans schéma, ajouter http://
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://' + url;
    }

    _baseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, _baseUrl);
  }
}
