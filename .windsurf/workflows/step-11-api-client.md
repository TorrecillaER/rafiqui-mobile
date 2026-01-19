---
description: Configurar cliente API para conectar con Backend
---

# Configurar Cliente API en Flutter

Este workflow configura el cliente HTTP para conectar la app móvil con el backend NestJS.

## Contexto

- **App Móvil**: Flutter en `rafiqui-operators-mobile`
- **Backend**: NestJS en `rafiqui-back` (puerto 4000)
- **Base URL**: `http://localhost:4000` (desarrollo) o IP de la máquina

## Pasos

### 1. Agregar dependencias HTTP

Actualizar `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  # ... dependencias existentes ...
  
  # HTTP Client
  dio: ^5.4.0
  
  # Estado y almacenamiento
  shared_preferences: ^2.2.2
  
  # Manejo de JSON
  json_annotation: ^4.8.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  # ... dependencias existentes ...
  
  # Generación de código JSON
  json_serializable: ^6.7.1
  build_runner: ^2.4.8
```

// turbo
### 2. Instalar dependencias

```bash
flutter pub get
```

### 3. Crear configuración de API

Crear `lib/config/api_config.dart`:

```dart
class ApiConfig {
  // Cambiar a la IP de tu máquina para pruebas en dispositivo físico
  // Para emulador Android: 10.0.2.2
  // Para simulador iOS: localhost
  static const String baseUrl = 'http://10.0.2.2:4000';
  
  // Alternativa para dispositivo físico (cambiar IP)
  // static const String baseUrl = 'http://192.168.1.XXX:4000';
  
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Endpoints
  static const String login = '/auth/login';
  static const String users = '/users';
  static const String collectionRequests = '/collection-requests';
  static const String assets = '/assets';
  static const String inspections = '/inspections';
}
```

### 4. Crear cliente API con Dio

Crear `lib/services/api_client.dart`:

```dart
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiClient {
  static ApiClient? _instance;
  late Dio _dio;
  String? _authToken;

  ApiClient._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Interceptor para logging
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));

    // Interceptor para auth token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_authToken != null) {
          options.headers['Authorization'] = 'Bearer $_authToken';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expirado, limpiar sesión
          clearToken();
        }
        return handler.next(error);
      },
    ));
  }

  static ApiClient get instance {
    _instance ??= ApiClient._internal();
    return _instance!;
  }

  Dio get dio => _dio;

  // Gestión de token
  Future<void> setToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
  }

  Future<void> clearToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  bool get isAuthenticated => _authToken != null;

  // Métodos HTTP genéricos
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.get<T>(path, queryParameters: queryParameters);
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.post<T>(path, data: data, queryParameters: queryParameters);
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.put<T>(path, data: data, queryParameters: queryParameters);
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.patch<T>(path, data: data, queryParameters: queryParameters);
  }

  Future<Response<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _dio.delete<T>(path, queryParameters: queryParameters);
  }

  // Upload de archivos (para fotos de evidencia)
  Future<Response<T>> uploadFile<T>(
    String path,
    String filePath, {
    String fieldName = 'file',
    Map<String, dynamic>? extraData,
  }) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(filePath),
      ...?extraData,
    });
    return _dio.post<T>(path, data: formData);
  }
}
```

### 5. Crear clase de respuesta API

Crear `lib/models/api_response.dart`:

```dart
class ApiResponse<T> {
  final T? data;
  final String? error;
  final int statusCode;
  final bool success;

  ApiResponse({
    this.data,
    this.error,
    required this.statusCode,
  }) : success = statusCode >= 200 && statusCode < 300;

  factory ApiResponse.success(T data, {int statusCode = 200}) {
    return ApiResponse(
      data: data,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.error(String message, {int statusCode = 500}) {
    return ApiResponse(
      error: message,
      statusCode: statusCode,
    );
  }
}
```

### 6. Crear servicio base

Crear `lib/services/base_service.dart`:

```dart
import 'package:dio/dio.dart';
import 'api_client.dart';
import '../models/api_response.dart';

abstract class BaseService {
  final ApiClient _client = ApiClient.instance;

  ApiClient get client => _client;

  // Wrapper para manejar errores
  Future<ApiResponse<T>> safeCall<T>(
    Future<Response<dynamic>> Function() apiCall,
    T Function(dynamic json) fromJson,
  ) async {
    try {
      final response = await apiCall();
      final data = fromJson(response.data);
      return ApiResponse.success(data, statusCode: response.statusCode ?? 200);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode ?? 500;
      final message = _extractErrorMessage(e);
      return ApiResponse.error(message, statusCode: statusCode);
    } catch (e) {
      return ApiResponse.error(e.toString(), statusCode: 500);
    }
  }

  // Wrapper para listas
  Future<ApiResponse<List<T>>> safeCallList<T>(
    Future<Response<dynamic>> Function() apiCall,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    try {
      final response = await apiCall();
      final List<dynamic> jsonList = response.data as List<dynamic>;
      final data = jsonList
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
      return ApiResponse.success(data, statusCode: response.statusCode ?? 200);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode ?? 500;
      final message = _extractErrorMessage(e);
      return ApiResponse.error(message, statusCode: statusCode);
    } catch (e) {
      return ApiResponse.error(e.toString(), statusCode: 500);
    }
  }

  String _extractErrorMessage(DioException e) {
    if (e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'].toString();
      }
    }
    
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Tiempo de conexión agotado';
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de respuesta agotado';
      case DioExceptionType.connectionError:
        return 'Error de conexión. Verifica tu internet.';
      default:
        return e.message ?? 'Error desconocido';
    }
  }
}
```

### 7. Inicializar cliente en main.dart

Actualizar `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'services/api_client.dart';
// ... otros imports ...

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Cargar token guardado si existe
  await ApiClient.instance.loadToken();
  
  runApp(const MyApp());
}

// ... resto del código ...
```

### 8. Crear widget de verificación de conexión

Crear `lib/widgets/connection_status.dart`:

```dart
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../config/api_config.dart';

class ConnectionStatus extends StatefulWidget {
  const ConnectionStatus({super.key});

  @override
  State<ConnectionStatus> createState() => _ConnectionStatusState();
}

class _ConnectionStatusState extends State<ConnectionStatus> {
  bool _isConnected = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    setState(() => _isChecking = true);
    
    try {
      final response = await ApiClient.instance.dio.get('/health');
      setState(() {
        _isConnected = response.statusCode == 200;
        _isChecking = false;
      });
    } catch (e) {
      setState(() {
        _isConnected = false;
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Chip(
        avatar: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: Text('Verificando...'),
      );
    }

    return Chip(
      avatar: Icon(
        _isConnected ? Icons.cloud_done : Icons.cloud_off,
        size: 18,
        color: _isConnected ? Colors.green : Colors.red,
      ),
      label: Text(_isConnected ? 'Conectado' : 'Sin conexión'),
      backgroundColor: _isConnected 
          ? Colors.green.withOpacity(0.1) 
          : Colors.red.withOpacity(0.1),
    );
  }
}
```

// turbo
### 9. Verificar configuración

```bash
flutter analyze
flutter run
```

## Estructura de Archivos Creados

```
lib/
├── config/
│   └── api_config.dart
├── models/
│   └── api_response.dart
├── services/
│   ├── api_client.dart
│   └── base_service.dart
└── widgets/
    └── connection_status.dart
```

## Verificación Final

- [ ] Dependencias instaladas (dio, shared_preferences)
- [ ] ApiConfig con URL del backend
- [ ] ApiClient singleton funcionando
- [ ] BaseService con manejo de errores
- [ ] Token persistence con SharedPreferences
- [ ] Widget de estado de conexión
- [ ] App compila sin errores

## Notas Importantes

**Para emulador Android**: Usa `10.0.2.2:4000` (mapea a localhost del host)

**Para simulador iOS**: Usa `localhost:4000`

**Para dispositivo físico**: Usa la IP de tu máquina en la red local (ej: `192.168.1.100:4000`)

## Siguiente Paso

Continúa con `/step-12-connect-login` para conectar la pantalla de login con el backend.
