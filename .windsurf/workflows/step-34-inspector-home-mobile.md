---
description: Conectar pantalla del home del inspector con datos reales del backend
---

# Conectar Home del Inspector con Backend

Este workflow conecta la pantalla del dashboard del inspector (`InspectorDashboardScreen`) con los endpoints reales del backend.

## Contexto

- **App Móvil**: Flutter en `rafiqui-operators-mobile`
- **Backend**: NestJS en `rafiqui-back` (puerto 4000)
- **Pantalla existente**: `lib/screens/inspector/inspector_dashboard_screen.dart`
- **Modelo existente**: `lib/models/inspector_stats.dart`
- **Endpoints**:
  - `GET /inspections/stats/:inspectorId` - Estadísticas del inspector
  - `GET /inspections/recent/:inspectorId` - Últimas inspecciones

## Objetivo

Reemplazar los datos mock del dashboard del inspector con datos reales del backend.

## Pasos

### 1. Actualizar modelo InspectorStats

Modificar `lib/models/inspector_stats.dart` para agregar factory fromJson:

```dart
import 'package:flutter/material.dart';

enum InspectionResult {
  recycling,    // Reciclaje
  reuse,        // Reutilización/Reuso
  art,          // Arte/Potencial Artístico
}

extension InspectionResultExtension on InspectionResult {
  String get displayName {
    switch (this) {
      case InspectionResult.recycling:
        return 'RECICLAJE';
      case InspectionResult.reuse:
        return 'REUTILIZACIÓN';
      case InspectionResult.art:
        return 'ARTE';
    }
  }

  String get shortName {
    switch (this) {
      case InspectionResult.recycling:
        return 'Reciclaje';
      case InspectionResult.reuse:
        return 'Reuso Directo';
      case InspectionResult.art:
        return 'Potencial Artístico';
    }
  }

  Color get color {
    switch (this) {
      case InspectionResult.recycling:
        return const Color(0xFF93E1D8); // Tiffany Blue
      case InspectionResult.reuse:
        return const Color(0xFF10B981); // Green
      case InspectionResult.art:
        return const Color(0xFFE6086A); // Primary Pink
    }
  }

  IconData get icon {
    switch (this) {
      case InspectionResult.recycling:
        return Icons.recycling;
      case InspectionResult.reuse:
        return Icons.autorenew;
      case InspectionResult.art:
        return Icons.palette;
    }
  }
}

class InspectorStats {
  final int recyclingCount;
  final int reuseCount;
  final int artCount;
  final double monthlyGoalProgress;
  final String impactMessage;
  final String impactHighlight;
  final String inspectorName;
  final String stationId;

  InspectorStats({
    required this.recyclingCount,
    required this.reuseCount,
    required this.artCount,
    required this.monthlyGoalProgress,
    required this.impactMessage,
    required this.impactHighlight,
    this.inspectorName = 'Inspector',
    this.stationId = '#01',
  });

  factory InspectorStats.fromJson(Map<String, dynamic> json) {
    return InspectorStats(
      recyclingCount: json['recyclingCount'] as int? ?? 0,
      reuseCount: json['reuseCount'] as int? ?? 0,
      artCount: json['artCount'] as int? ?? 0,
      monthlyGoalProgress: (json['monthlyGoalProgress'] as num?)?.toDouble() ?? 0.0,
      impactMessage: json['impactMessage'] as String? ?? 'Contribuyendo al medio ambiente.',
      impactHighlight: json['impactHighlight'] as String? ?? '0 paneles',
      inspectorName: json['inspectorName'] as String? ?? 'Inspector',
      stationId: json['stationId'] as String? ?? '#01',
    );
  }

  int get totalInspected => recyclingCount + reuseCount + artCount;
}

enum RecentInspectionStatus {
  approved,   // Aprobado
  rejected,   // Rechazado
  inReview,   // En Revisión
}

extension RecentInspectionStatusExtension on RecentInspectionStatus {
  String get displayName {
    switch (this) {
      case RecentInspectionStatus.approved:
        return 'APROBADO';
      case RecentInspectionStatus.rejected:
        return 'RECHAZADO';
      case RecentInspectionStatus.inReview:
        return 'EN REVISIÓN';
    }
  }

  Color get color {
    switch (this) {
      case RecentInspectionStatus.approved:
        return const Color(0xFF10B981);
      case RecentInspectionStatus.rejected:
        return const Color(0xFFEF4444);
      case RecentInspectionStatus.inReview:
        return const Color(0xFFF59E0B);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case RecentInspectionStatus.approved:
        return const Color(0xFF10B981).withValues(alpha: 0.1);
      case RecentInspectionStatus.rejected:
        return const Color(0xFFEF4444).withValues(alpha: 0.1);
      case RecentInspectionStatus.inReview:
        return const Color(0xFFF59E0B).withValues(alpha: 0.1);
    }
  }

  IconData get icon {
    switch (this) {
      case RecentInspectionStatus.approved:
        return Icons.check_circle;
      case RecentInspectionStatus.rejected:
        return Icons.cancel;
      case RecentInspectionStatus.inReview:
        return Icons.pending;
    }
  }
}

class RecentInspection {
  final String id;
  final String panelId;
  final String panelType;
  final RecentInspectionStatus status;
  final String result;
  final DateTime inspectedAt;

  RecentInspection({
    required this.id,
    required this.panelType,
    required this.status,
    required this.inspectedAt,
    this.panelId = '',
    this.result = 'REUSE',
  });

  factory RecentInspection.fromJson(Map<String, dynamic> json) {
    return RecentInspection(
      id: json['id'] as String? ?? '',
      panelId: json['panelId'] as String? ?? '',
      panelType: json['panelType'] as String? ?? 'Panel Solar',
      status: _parseStatus(json['status'] as String?),
      result: json['result'] as String? ?? 'REUSE',
      inspectedAt: json['inspectedAt'] != null
          ? DateTime.parse(json['inspectedAt'] as String)
          : DateTime.now(),
    );
  }

  static RecentInspectionStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return RecentInspectionStatus.approved;
      case 'rejected':
        return RecentInspectionStatus.rejected;
      case 'inreview':
      case 'in_review':
        return RecentInspectionStatus.inReview;
      default:
        return RecentInspectionStatus.inReview;
    }
  }

  String get formattedTime {
    final hour = inspectedAt.hour;
    final minute = inspectedAt.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
```

### 2. Crear servicio de inspector

Crear `lib/services/inspector_stats_service.dart`:

```dart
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
}
```

### 3. Actualizar InspectorDashboardScreen

Modificar `lib/screens/inspector/inspector_dashboard_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/inspector_stats.dart';
import '../../services/inspector_stats_service.dart';
import '../../config/mock_users.dart';

class InspectorDashboardScreen extends StatefulWidget {
  const InspectorDashboardScreen({super.key});

  @override
  State<InspectorDashboardScreen> createState() => _InspectorDashboardScreenState();
}

class _InspectorDashboardScreenState extends State<InspectorDashboardScreen> {
  final InspectorStatsService _statsService = InspectorStatsService();
  
  bool _isLoading = true;
  String? _error;
  
  String _userName = 'Inspector';
  String _stationId = '#01';
  final String _currentShift = 'TURNO MAÑANA';
  
  InspectorStats _stats = InspectorStats(
    recyclingCount: 0,
    reuseCount: 0,
    artCount: 0,
    monthlyGoalProgress: 0,
    impactHighlight: '0 paneles',
    impactMessage: 'Cargando datos...',
  );

  List<RecentInspection> _recentInspections = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Cargar estadísticas y últimas inspecciones en paralelo
      final results = await Future.wait([
        _statsService.getStats(MockUsers.inspectorId),
        _statsService.getRecentInspections(MockUsers.inspectorId, limit: 5),
      ]);

      final statsResponse = results[0] as ApiResponse<InspectorStats>;
      final recentResponse = results[1] as ApiResponse<List<RecentInspection>>;

      if (mounted) {
        setState(() {
          _isLoading = false;
          
          if (statsResponse.success && statsResponse.data != null) {
            _stats = statsResponse.data!;
            _userName = _stats.inspectorName;
            _stationId = _stats.stationId;
          } else {
            _error = statsResponse.error;
          }

          if (recentResponse.success && recentResponse.data != null) {
            _recentInspections = recentResponse.data!;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  String get _currentDate {
    final months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.dark,
        ),
        child: SafeArea(
          child: _isLoading
              ? _buildLoadingState()
              : _error != null
                  ? _buildErrorState()
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      color: AppColors.primary,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeader(),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 24),
                                  _buildGreeting(),
                                  const SizedBox(height: 24),
                                  _buildOverviewSection(),
                                  const SizedBox(height: 24),
                                  _buildImpactCard(),
                                  const SizedBox(height: 24),
                                  _buildRecentInspections(),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 16),
          Text(
            'Cargando estadísticas...',
            style: TextStyle(color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Error desconocido',
              style: TextStyle(
                color: AppColors.textLight.withValues(alpha: 0.8),
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ... resto de los métodos de build sin cambios (_buildHeader, _buildGreeting, etc.)
  // Solo asegurarse de usar _stats, _userName, _stationId y _recentInspections
  // en lugar de los valores mock hardcodeados

  Widget _buildHeader() {
    return Container(
      child: Row(
        children: [
          // Logo
          Container(
            width: 100,
            height: 100,
            padding: const EdgeInsets.all(8),
            child: Image.network(
              'https://res.cloudinary.com/dszhbfyki/image/upload/v1768530966/logo-removebg-preview.png',
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.eco, color: AppColors.primary, size: 60);
              },
            ),
          ),
          const Spacer(),
          // Shift info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _currentShift,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              Text(
                _currentDate,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.secondary),
            onPressed: _loadData,
          ),
        ],
      ),
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textLight,
            ),
            children: [
              const TextSpan(text: 'Hola, '),
              TextSpan(
                text: _userName,
                style: const TextStyle(color: AppColors.secondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Resumen de estación de triaje $_stationId',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textLight.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'OVERVIEW PANELES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textLight.withValues(alpha: 0.6),
                letterSpacing: 0.5,
              ),
            ),
            const Icon(
              Icons.info_outline,
              size: 18,
              color: AppColors.secondary,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildStatCard(
          InspectionResult.recycling,
          _stats.recyclingCount,
        ),
        const SizedBox(height: 12),
        _buildStatCard(
          InspectionResult.reuse,
          _stats.reuseCount,
        ),
        const SizedBox(height: 12),
        _buildStatCard(
          InspectionResult.art,
          _stats.artCount,
        ),
      ],
    );
  }

  Widget _buildStatCard(InspectionResult result, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: AppShadows.medium,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: result.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              result.icon,
              color: result.color,
              size: 24,
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              Text(
                result.displayName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLight.withValues(alpha: 0.6),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImpactCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TRAZABILIDAD & IMPACTO',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textLight.withValues(alpha: 0.6),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.oxfordBlue,
                AppColors.oxfordBlue.withValues(alpha: 0.85),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.eco,
                      color: AppColors.secondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'IMPACTO REAL',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(
                      text: _stats.impactHighlight,
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(text: ' ${_stats.impactMessage}'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Progress bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'META MENSUAL',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white60,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    '${(_stats.monthlyGoalProgress * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _stats.monthlyGoalProgress,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Motivational message
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: AppColors.secondary,
                size: 24,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  '¡Tu trabajo está transformando residuos en recursos valiosos para la comunidad!',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentInspections() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ÚLTIMAS INSPECCIONES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textLight.withValues(alpha: 0.6),
                letterSpacing: 0.5,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: View all inspections
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'VER TODO',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_recentInspections.isEmpty)
          _buildEmptyInspections()
        else
          ..._recentInspections.map((inspection) => _buildInspectionItem(inspection)),
      ],
    );
  }

  Widget _buildEmptyInspections() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: AppColors.textLight.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'Sin inspecciones recientes',
            style: TextStyle(
              color: AppColors.textLight.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Escanea un panel para comenzar',
            style: TextStyle(
              color: AppColors.textLight.withValues(alpha: 0.4),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectionItem(RecentInspection inspection) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Status icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: inspection.status.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              inspection.status.icon,
              color: inspection.status.color,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inspection.id,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  inspection.panelType,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textLight.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          // Status badge and time
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: inspection.status.backgroundColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  inspection.status.displayName,
                  style: TextStyle(
                    color: inspection.status.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                inspection.formattedTime,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

### 4. Agregar inspectorId a MockUsers

Verificar que `lib/config/mock_users.dart` tenga el ID del inspector:

```dart
class MockUsers {
  static const String collectorId = 'COLLECTOR_UUID_HERE';
  static const String inspectorId = 'INSPECTOR_UUID_HERE';
  
  // Alternativamente, usar emails
  static const String collectorEmail = 'collector@rafiqui.com';
  static const String inspectorEmail = 'inspector@rafiqui.com';
}
```

// turbo
### 5. Verificar compilación

```bash
flutter analyze
```

// turbo
### 6. Ejecutar la app

```bash
flutter run
```

## Estructura de Archivos Modificados

```
lib/
├── config/
│   └── mock_users.dart  (agregar inspectorId)
├── models/
│   └── inspector_stats.dart  (actualizado con fromJson)
├── services/
│   └── inspector_stats_service.dart  (nuevo)
└── screens/
    └── inspector/
        └── inspector_dashboard_screen.dart  (actualizado)
```

## Verificación Final

- [ ] Modelo `InspectorStats` tiene factory `fromJson`
- [ ] Modelo `RecentInspection` tiene factory `fromJson`
- [ ] Servicio `InspectorStatsService` creado
- [ ] Pantalla carga datos del backend al iniciar
- [ ] Pull-to-refresh funciona
- [ ] Estados de loading y error se muestran correctamente
- [ ] Nombre del inspector y estación se muestran desde el backend
- [ ] Contadores de reciclaje, reuso y arte se muestran correctamente
- [ ] Últimas inspecciones se cargan y muestran

## Notas de Implementación

1. **Mock Users**: Por ahora se usa un ID fijo del inspector. Cuando se implemente auth, obtener el ID del usuario autenticado.

2. **Mapeo de resultados**:
   - `RECYCLE` → `recyclingCount`
   - `REUSE` → `reuseCount`
   - `ART` → `artCount`

3. **Meta mensual**: Se calcula como porcentaje de 200 inspecciones/mes en el backend.

4. **Impacto**: Se genera dinámicamente basado en los materiales reciclados asociados a las inspecciones del inspector.

## Siguiente Paso

Considera implementar:
- Autenticación real para obtener el inspectorId
- Historial completo de inspecciones
- Filtros por fecha en las estadísticas
- Notificaciones de nuevos paneles para inspeccionar
