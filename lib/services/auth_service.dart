import 'package:dio/dio.dart';
import '../models/user_profile.dart';
import 'api_client.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _apiClient = ApiClient.instance;

  Future<UserProfile> login(String email, String password) async {
    try {
      final response = await _apiClient.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      final data = response.data;
      final token = data['access_token'];
      final userData = data['user'];

      if (token != null) {
        await _apiClient.setToken(token);
      }

      // Adaptar respuesta del backend al modelo UserProfile
      // Nota: El backend actualmente devuelve id, email, name, role.
      // Los campos phone, assignedZone y preferences se manejan con valores por defecto
      // hasta que el backend los soporte completamente.
      return UserProfile(
        id: userData['id'],
        fullName: userData['name'],
        email: userData['email'],
        phone: userData['phone'] ?? '',
        assignedZone: userData['assignedZone'] ?? 'Zona General',
        role: userData['role'],
        preferences: UserPreferences(),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Credenciales incorrectas');
      }
      throw Exception('Error de conexión: ${e.message}');
    } catch (e) {
      throw Exception('Error inesperado: $e');
    }
  }

  Future<void> logout() async {
    await _apiClient.clearToken();
  }
  
  bool get isAuthenticated => _apiClient.isAuthenticated;
}
