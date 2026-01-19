import '../models/inspector_stats.dart';
import '../models/api_response.dart';
import 'base_service.dart';

class InspectorStatsService extends BaseService {
  static final InspectorStatsService _instance = InspectorStatsService._internal();
  factory InspectorStatsService() => _instance;
  InspectorStatsService._internal();

  /// Obtener estadísticas del inspector
  Future<ApiResponse<InspectorStats>> getStats(String inspectorId) async {
    return safeCall(
      () => client.get('/inspections/stats/$inspectorId'),
      (json) => InspectorStats.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Obtener estadísticas por email
  Future<ApiResponse<InspectorStats>> getStatsByEmail(String email) async {
    return safeCall(
      () => client.get('/inspections/stats-by-email/$email'),
      (json) => InspectorStats.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Obtener últimas inspecciones
  Future<ApiResponse<List<RecentInspection>>> getRecentInspections(
    String inspectorId, {
    int limit = 10,
  }) async {
    return safeCallList(
      () => client.get(
        '/inspections/recent/$inspectorId',
        queryParameters: {'limit': limit.toString()},
      ),
      (json) => RecentInspection.fromJson(json),
    );
  }

  /// Obtener últimas inspecciones por email
  Future<ApiResponse<List<RecentInspection>>> getRecentInspectionsByEmail(
    String email, {
    int limit = 10,
  }) async {
    return safeCallList(
      () => client.get(
        '/inspections/recent-by-email/$email',
        queryParameters: {'limit': limit.toString()},
      ),
      (json) => RecentInspection.fromJson(json),
    );
  }
}
