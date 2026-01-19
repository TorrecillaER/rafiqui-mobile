class ApiConfig {
  // URL de producción en Render
  static String get baseUrl {
    return 'https://rafiqui-back.onrender.com';
  }
  
  // Configuración local para desarrollo (descomentar si es necesario)
  // static const String baseUrl = 'http://192.168.100.155:4000';
  // Para emulador Android: 'http://10.0.2.2:4000'
  // Para iOS simulator: 'http://localhost:4000'
  
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Endpoints
  static const String login = '/auth/login';
  static const String users = '/users';
  static const String collectionRequests = '/collection-requests';
  static const String assets = '/assets';
  static const String inspections = '/inspections';
}
