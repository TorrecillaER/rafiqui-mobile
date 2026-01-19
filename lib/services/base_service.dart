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
