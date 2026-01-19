import '../models/collection_history.dart';
import '../models/api_response.dart';
import 'base_service.dart';

class CollectorHistoryService extends BaseService {
  static final CollectorHistoryService _instance = CollectorHistoryService._internal();
  factory CollectorHistoryService() => _instance;
  CollectorHistoryService._internal();

  Future<ApiResponse<List<CollectionHistory>>> getHistory({
    String? collectorId,
    String? status,
  }) async {
    try {
      String endpoint;
      Map<String, dynamic>? queryParams;

      if (collectorId != null) {
        endpoint = '/collection-requests/history/$collectorId';
        if (status != null) {
          queryParams = {'status': status};
        }
      } else {
        endpoint = '/collection-requests';
        queryParams = {'status': status ?? 'COMPLETED'};
      }

      return safeCallList(
        () => client.get(endpoint, queryParameters: queryParams),
        (json) => CollectionHistory.fromJson(json),
      );
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<List<CollectionHistory>>> getHistoryByEmail({
    required String email,
    String? status,
  }) async {
    try {
      final queryParams = status != null ? {'status': status} : null;
      
      return safeCallList(
        () => client.get(
          '/collection-requests/history-by-email/$email',
          queryParameters: queryParams,
        ),
        (json) => CollectionHistory.fromJson(json),
      );
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<CollectorStats>> getStats(String collectorId) async {
    return safeCall(
      () => client.get('/collection-requests/stats/$collectorId'),
      (json) => CollectorStats.fromJson(json as Map<String, dynamic>),
    );
  }
}

class CollectorStats {
  final int totalCollections;
  final int completedCollections;
  final int totalPanels;
  final double totalWeight;

  CollectorStats({
    required this.totalCollections,
    required this.completedCollections,
    required this.totalPanels,
    required this.totalWeight,
  });

  factory CollectorStats.fromJson(Map<String, dynamic> json) {
    return CollectorStats(
      totalCollections: json['totalCollections'] as int? ?? 0,
      completedCollections: json['completedCollections'] as int? ?? 0,
      totalPanels: json['totalPanels'] as int? ?? 0,
      totalWeight: (json['totalWeight'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
