/// App-wide string constants
class AppStrings {
  // Auth
  static const String authTitle = 'Authentification';
  static const String enterPin = 'Entrez le code PIN';
  static const String scanQrCode = 'Scannez le code QR';
  static const String verify = 'Vérifier';
  static const String pinLabel = 'Code PIN (6 chiffres)';

  // Errors
  static const String errorChallengeUsed =
      'Ce QR code a déjà été utilisé. Veuillez rafraîchir.';
  static const String errorUnexistChallenge = 'Le QR code n\'est pas valide.';
  static const String errorChallengeTimeOut =
      'Le QR code a expiré. Veuillez rafraîchir.';
  static const String errorInvalidPin = 'Le PIN saisi est incorrect.';
  static const String errorUnfoundPin = 'Le PIN n\'existe pas.';
  static const String errorBlockedPin =
      'Trop de tentatives. Attendez 5 minutes.';
  static const String errorNetwork =
      'Erreur de connexion. Vérifiez votre connexion Internet.';
  static const String errorTimeout =
      'Délai d\'attente dépassé. Veuillez réessayer.';
  static const String errorUnknown = 'Erreur inconnue. Veuillez réessayer.';

  // Remote Control
  static const String remoteTitle = 'Contrôle Distant';
  static const String connected = 'Connecté';
  static const String disconnected = 'Déconnecté';
  static const String sendingCommand = 'Envoi de la commande...';
  static const String commandSuccess = 'Commande exécutée';
  static const String commandFailed = 'Erreur lors de l\'exécution';

  // General
  static const String loading = 'Chargement...';
  static const String retry = 'Réessayer';
  static const String cancel = 'Annuler';
  static const String ok = 'OK';
}
