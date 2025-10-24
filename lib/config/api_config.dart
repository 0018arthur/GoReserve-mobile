class ApiConfig {
  // Configuration pour différents environnements
  
  // IMPORTANT: Remplacez cette IP par l'IP de votre PC
  // Pour la trouver : cmd -> ipconfig -> IPv4 Address
  static const String _pcIpAddress = '10.151.185.247'; // ⚠️ CHANGEZ CETTE IP
  
  // URLs selon l'environnement
  static const String _localhostUrl = 'http://localhost:8080';
  static const String _physicalDeviceUrl = 'http://$_pcIpAddress:8080';
  
  // Configuration automatique selon le type d'appareil
  static String get baseUrl {
    // Si vous testez sur émulateur Android Studio : localhost
    // Si vous testez sur téléphone physique : IP du PC
    return _physicalDeviceUrl; // Changez en _localhostUrl pour émulateur
  }
  
  static String get apiUrl => '$baseUrl/goreserve/v1/';
  static String get authUrl => '${apiUrl}auth/';
  
  // Méthode pour changer dynamiquement l'environnement
  static String getUrlForEnvironment(Environment env) {
    switch (env) {
      case Environment.localhost:
        return _localhostUrl;
      case Environment.physicalDevice:
        return _physicalDeviceUrl;
    }
  }
  
  // Headers par défaut
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Configuration de timeout
  static const Duration timeout = Duration(seconds: 30);
  
  // Debug info
  static void printConfig() {
    print('🌐 Configuration API:');
    print('   Base URL: $baseUrl');
    print('   API URL: $apiUrl');
    print('   Auth URL: $authUrl');
  }
}

enum Environment {
  localhost,
  physicalDevice,
}

// Classe helper pour détecter l'environnement
class EnvironmentDetector {
  static Environment detectEnvironment() {
    // Vous pouvez implémenter une logique de détection automatique ici
    // Pour l'instant, retournons physicalDevice par défaut
    return Environment.physicalDevice;
  }
}
