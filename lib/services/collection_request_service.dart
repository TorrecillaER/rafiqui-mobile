import '../models/collection_request.dart';
import '../models/api_response.dart';
import 'base_service.dart';

class CollectionRequestService extends BaseService {
  static final CollectionRequestService _instance = CollectionRequestService._internal();
  factory CollectionRequestService() => _instance;
  CollectionRequestService._internal();

  // Obtener todas las solicitudes
  Future<ApiResponse<List<CollectionRequest>>> getAll() async {
    return safeCallList(
      () => client.get('/collection-requests'),
      (json) => CollectionRequest.fromJson(json),
    );
  }

  // Obtener solicitudes pendientes (para asignar)
  Future<ApiResponse<List<CollectionRequest>>> getPending() async {
    return safeCallList(
      () => client.get('/collection-requests', queryParameters: {'status': 'PENDING'}),
      (json) => CollectionRequest.fromJson(json),
    );
  }

  // Obtener solicitudes asignadas al recolector actual
  Future<ApiResponse<List<CollectionRequest>>> getMyAssigned(String collectorId) async {
    return safeCallList(
      () => client.get('/collection-requests', queryParameters: {
        'assignedCollectorId': collectorId,
        'status': 'ASSIGNED,IN_PROGRESS',
      }),
      (json) => CollectionRequest.fromJson(json),
    );
  }

  // Obtener una solicitud por ID
  Future<ApiResponse<CollectionRequest>> getById(String id) async {
    return safeCall(
      () => client.get('/collection-requests/$id'),
      (json) => CollectionRequest.fromJson(json as Map<String, dynamic>),
    );
  }

  // Asignar solicitud a un recolector
  Future<ApiResponse<CollectionRequest>> assign(String id, String collectorId) async {
    return safeCall(
      () => client.patch('/collection-requests/$id', data: {
        'status': 'ASSIGNED',
        'assignedCollectorId': collectorId,
      }),
      (json) => CollectionRequest.fromJson(json as Map<String, dynamic>),
    );
  }

  // Iniciar recolección
  Future<ApiResponse<CollectionRequest>> startCollection(String id) async {
    return safeCall(
      () => client.patch('/collection-requests/$id', data: {
        'status': 'IN_PROGRESS',
      }),
      (json) => CollectionRequest.fromJson(json as Map<String, dynamic>),
    );
  }

  // Completar recolección
  Future<ApiResponse<CollectionRequest>> complete(String id) async {
    return safeCall(
      () => client.patch('/collection-requests/$id', data: {
        'status': 'COMPLETED',
        'completedAt': DateTime.now().toIso8601String(),
      }),
      (json) => CollectionRequest.fromJson(json as Map<String, dynamic>),
    );
  }
}
