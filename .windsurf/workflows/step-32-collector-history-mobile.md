---
description: Conectar pantalla de historial del collector con datos reales del backend
---

# Conectar Historial del Collector con Backend

Este workflow conecta la pantalla de historial del collector (`CollectorHistoryScreen`) con los endpoints reales del backend.

## Contexto

- **App Móvil**: Flutter en `rafiqui-operators-mobile`
- **Backend**: NestJS en `rafiqui-back` (puerto 4000)
- **Pantalla existente**: `lib/screens/collector/collector_history_screen.dart`
- **Modelo existente**: `lib/models/collection_history.dart`
- **Endpoint**: `GET /collection-requests/history/:collectorId`

## Objetivo

Reemplazar los datos mock de la pantalla de historial con datos reales del backend.

## Pasos

### 1. Actualizar modelo CollectionHistory

Modificar `lib/models/collection_history.dart` para agregar factory fromJson:

```dart
import 'package:flutter/material.dart';

enum CollectionStatus {
  completed,   // COMPLETADO
  inPlant,     // EN PLANTA (WAREHOUSE_RECEIVED)
  incident,    // INCIDENCIA
  inProgress,  // EN PROGRESO
}

extension CollectionStatusExtension on CollectionStatus {
  String get displayName {
    switch (this) {
      case CollectionStatus.completed:
        return 'COMPLETADO';
      case CollectionStatus.inPlant:
        return 'EN PLANTA';
      case CollectionStatus.incident:
        return 'INCIDENCIA';
      case CollectionStatus.inProgress:
        return 'EN PROGRESO';
    }
  }

  Color get color {
    switch (this) {
      case CollectionStatus.completed:
        return const Color(0xFF10B981); // Green
      case CollectionStatus.inPlant:
        return const Color(0xFF3B82F6); // Blue
      case CollectionStatus.incident:
        return const Color(0xFFEF4444); // Red
      case CollectionStatus.inProgress:
        return const Color(0xFFF59E0B); // Amber
    }
  }

  Color get backgroundColor {
    switch (this) {
      case CollectionStatus.completed:
        return const Color(0xFF10B981).withValues(alpha: 0.1);
      case CollectionStatus.inPlant:
        return const Color(0xFF3B82F6).withValues(alpha: 0.1);
      case CollectionStatus.incident:
        return const Color(0xFFEF4444).withValues(alpha: 0.1);
      case CollectionStatus.inProgress:
        return const Color(0xFFF59E0B).withValues(alpha: 0.1);
    }
  }
}

class CollectionHistory {
  final String id;
  final String lotId;
  final String location;
  final String panelInfo;
  final String resultInfo;
  final CollectionStatus status;
  final DateTime date;
  final bool hasIncidentReport;
  final int actualCount;
  final int estimatedCount;

  CollectionHistory({
    required this.id,
    required this.lotId,
    required this.location,
    required this.panelInfo,
    required this.resultInfo,
    required this.status,
    required this.date,
    this.hasIncidentReport = false,
    this.actualCount = 0,
    this.estimatedCount = 0,
  });

  factory CollectionHistory.fromJson(Map<String, dynamic> json) {
    final status = _parseStatus(json['status'] as String?);
    final actualCount = json['actualCount'] as int? ?? 0;
    final estimatedCount = json['estimatedCount'] as int? ?? 0;
    
    // Calcular peso estimado (20kg por panel)
    final weightKg = actualCount * 20;
    final weightTons = (weightKg / 1000).toStringAsFixed(1);
    
    // Generar lotId a partir del ID (últimos 4 caracteres)
    final id = json['id'] as String;
    final lotId = 'RFK-${id.substring(id.length - 4).toUpperCase()}';
    
    // Construir panelInfo
    final panelInfo = '$actualCount Paneles • $weightTons Toneladas';
    
    // Construir resultInfo basado en status
    String resultInfo;
    switch (status) {
      case CollectionStatus.completed:
        resultInfo = 'Recolección completada';
        break;
      case CollectionStatus.inPlant:
        resultInfo = 'Verificado en planta';
        break;
      case CollectionStatus.inProgress:
        resultInfo = 'En proceso de recolección';
        break;
      case CollectionStatus.incident:
        resultInfo = 'Reporte de incidencia';
        break;
    }
    
    // Construir location
    final city = json['city'] as String? ?? '';
    final pickupAddress = json['pickupAddress'] as String? ?? '';
    final location = city.isNotEmpty ? '$pickupAddress, $city' : pickupAddress;
    
    // Parsear fecha
    DateTime date;
    if (json['completedAt'] != null) {
      date = DateTime.parse(json['completedAt'] as String);
    } else if (json['createdAt'] != null) {
      date = DateTime.parse(json['createdAt'] as String);
    } else {
      date = DateTime.now();
    }
    
    return CollectionHistory(
      id: id,
      lotId: lotId,
      location: location,
      panelInfo: panelInfo,
      resultInfo: resultInfo,
      status: status,
      date: date,
      hasIncidentReport: status == CollectionStatus.incident,
      actualCount: actualCount,
      estimatedCount: estimatedCount,
    );
  }

  static CollectionStatus _parseStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'COMPLETED':
        return CollectionStatus.completed;
      case 'WAREHOUSE_RECEIVED':
      case 'IN_PLANT':
        return CollectionStatus.inPlant;
      case 'IN_PROGRESS':
      case 'ASSIGNED':
        return CollectionStatus.inProgress;
      case 'INCIDENT':
      case 'CANCELLED':
        return CollectionStatus.incident;
      default:
        return CollectionStatus.completed;
    }
  }

  String get formattedDate {
    final months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  String get monthYear {
    final months = [
      'ENERO', 'FEBRERO', 'MARZO', 'ABRIL', 'MAYO', 'JUNIO',
      'JULIO', 'AGOSTO', 'SEPTIEMBRE', 'OCTUBRE', 'NOVIEMBRE', 'DICIEMBRE'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
```

### 2. Crear servicio de historial

Crear `lib/services/collector_history_service.dart`:

```dart
import '../models/collection_history.dart';
import '../models/api_response.dart';
import 'base_service.dart';

class CollectorHistoryService extends BaseService {
  static final CollectorHistoryService _instance = CollectorHistoryService._internal();
  factory CollectorHistoryService() => _instance;
  CollectorHistoryService._internal();

  /// Obtener historial de recolecciones del collector
  /// [collectorId] - ID del collector (puede ser null para obtener todas)
  /// [status] - Filtro de estado: COMPLETED, IN_PROGRESS, etc.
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
        // Sin collectorId, obtener todas las completadas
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

  /// Obtener historial por email del collector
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

  /// Obtener estadísticas del collector
  Future<ApiResponse<CollectorStats>> getStats(String collectorId) async {
    return safeCall(
      () => client.get('/collection-requests/stats/$collectorId'),
      (json) => CollectorStats.fromJson(json as Map<String, dynamic>),
    );
  }
}

class CollectorStats {
  final int completedCollections;
  final int activeCollections;
  final int totalPanelsCollected;
  final double estimatedWeightKg;
  final double estimatedWeightTons;

  CollectorStats({
    required this.completedCollections,
    required this.activeCollections,
    required this.totalPanelsCollected,
    required this.estimatedWeightKg,
    required this.estimatedWeightTons,
  });

  factory CollectorStats.fromJson(Map<String, dynamic> json) {
    return CollectorStats(
      completedCollections: json['completedCollections'] as int? ?? 0,
      activeCollections: json['activeCollections'] as int? ?? 0,
      totalPanelsCollected: json['totalPanelsCollected'] as int? ?? 0,
      estimatedWeightKg: (json['estimatedWeightKg'] as num?)?.toDouble() ?? 0,
      estimatedWeightTons: (json['estimatedWeightTons'] as num?)?.toDouble() ?? 0,
    );
  }
}
```

### 3. Actualizar CollectorHistoryScreen

Modificar `lib/screens/collector/collector_history_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/collection_history.dart';
import '../../services/collector_history_service.dart';

enum HistoryFilter { all, completed, inPlant }

class CollectorHistoryScreen extends StatefulWidget {
  const CollectorHistoryScreen({super.key});

  @override
  State<CollectorHistoryScreen> createState() => _CollectorHistoryScreenState();
}

class _CollectorHistoryScreenState extends State<CollectorHistoryScreen> {
  HistoryFilter _selectedFilter = HistoryFilter.all;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  
  final CollectorHistoryService _historyService = CollectorHistoryService();
  List<CollectionHistory> _allHistory = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Determinar el filtro de status para el backend
    String? statusFilter;
    switch (_selectedFilter) {
      case HistoryFilter.completed:
        statusFilter = 'COMPLETED';
        break;
      case HistoryFilter.inPlant:
        statusFilter = 'WAREHOUSE_RECEIVED';
        break;
      case HistoryFilter.all:
        statusFilter = 'COMPLETED,WAREHOUSE_RECEIVED,IN_PROGRESS';
        break;
    }

    // TODO: Reemplazar con el ID real del collector cuando haya auth
    // Por ahora, obtener todas las solicitudes completadas
    final response = await _historyService.getHistory(
      status: statusFilter,
    );

    setState(() {
      _isLoading = false;
      if (response.success && response.data != null) {
        _allHistory = response.data!;
      } else {
        _error = response.error ?? 'Error al cargar historial';
      }
    });
  }

  List<CollectionHistory> get _filteredHistory {
    var filtered = _allHistory;

    // Filtro adicional en cliente si es necesario
    switch (_selectedFilter) {
      case HistoryFilter.completed:
        filtered = filtered.where((item) => 
          item.status == CollectionStatus.completed
        ).toList();
        break;
      case HistoryFilter.inPlant:
        filtered = filtered.where((item) => 
          item.status == CollectionStatus.inPlant
        ).toList();
        break;
      case HistoryFilter.all:
        break;
    }

    return filtered;
  }

  Map<String, List<CollectionHistory>> get _groupedHistory {
    final grouped = <String, List<CollectionHistory>>{};
    for (final item in _filteredHistory) {
      final key = item.monthYear;
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(item);
    }
    return grouped;
  }

  Future<void> _loadMoreHistory() async {
    setState(() => _isLoadingMore = true);
    
    // TODO: Implementar paginación cuando el backend lo soporte
    await Future.delayed(const Duration(seconds: 1));
    
    setState(() => _isLoadingMore = false);
  }

  void _onFilterChanged(HistoryFilter filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.dark,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _isLoading
                    ? _buildLoadingState()
                    : _error != null
                        ? _buildErrorState()
                        : RefreshIndicator(
                            onRefresh: _loadHistory,
                            color: AppColors.primary,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 16),
                                  _buildFilters(),
                                  const SizedBox(height: 24),
                                  _buildHistoryList(),
                                  const SizedBox(height: 16),
                                  _buildLoadMoreButton(),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          ),
              ),
            ],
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
            'Cargando historial...',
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
              onPressed: _loadHistory,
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Historial',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Registro de rutas',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.secondary),
            onPressed: _loadHistory,
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        _buildFilterChip(HistoryFilter.all, 'TODOS'),
        const SizedBox(width: 8),
        _buildFilterChip(HistoryFilter.completed, 'COMPLETADOS'),
        const SizedBox(width: 8),
        _buildFilterChip(HistoryFilter.inPlant, 'EN PLANTA'),
      ],
    );
  }

  Widget _buildFilterChip(HistoryFilter filter, String label) {
    final isSelected = _selectedFilter == filter;
    
    return GestureDetector(
      onTap: () => _onFilterChanged(filter),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppGradients.primary : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.textLight : AppColors.textLight.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    final grouped = _groupedHistory;
    
    if (grouped.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(
                Icons.history,
                size: 64,
                color: AppColors.textLight.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No hay registros',
                style: TextStyle(
                  color: AppColors.textLight.withValues(alpha: 0.6),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Las recolecciones completadas aparecerán aquí',
                style: TextStyle(
                  color: AppColors.textLight.withValues(alpha: 0.4),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month header
            Padding(
              padding: const EdgeInsets.only(bottom: 12, top: 8),
              child: Text(
                entry.key,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLight.withValues(alpha: 0.5),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            // History cards
            ...entry.value.map((item) => _buildHistoryCard(item)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildHistoryCard(CollectionHistory item) {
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
        boxShadow: AppShadows.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with status and date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.status.backgroundColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.status.displayName,
                  style: TextStyle(
                    color: item.status.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              // Date
              Text(
                item.formattedDate,
                style: TextStyle(
                  color: AppColors.textLight.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Lot ID
          Text(
            'Lote #${item.lotId}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 12),
          // Location
          _buildDetailRow(Icons.location_city, item.location),
          const SizedBox(height: 8),
          // Panel info
          _buildDetailRow(Icons.solar_power, item.panelInfo),
          const SizedBox(height: 12),
          // Result row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    item.status == CollectionStatus.incident
                        ? Icons.warning_amber
                        : Icons.check_circle,
                    size: 16,
                    color: item.status == CollectionStatus.incident
                        ? AppColors.error
                        : AppColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.resultInfo,
                    style: TextStyle(
                      color: item.status == CollectionStatus.incident
                          ? AppColors.error
                          : AppColors.textLight.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              // Action button
              TextButton(
                onPressed: () {
                  // TODO: Navigate to detail or report
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  children: [
                    Text(
                      item.hasIncidentReport ? 'VER REPORTE' : 'DETALLE',
                      style: TextStyle(
                        color: item.hasIncidentReport 
                            ? AppColors.primary 
                            : AppColors.secondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: item.hasIncidentReport 
                          ? AppColors.primary 
                          : AppColors.secondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textLight.withValues(alpha: 0.6)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.textLight.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadMoreButton() {
    if (_filteredHistory.isEmpty) return const SizedBox.shrink();
    
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.secondary,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: OutlinedButton(
          onPressed: _isLoadingMore ? null : _loadMoreHistory,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.secondary,
            side: BorderSide.none,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
          ),
          child: _isLoadingMore
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.secondary),
                )
              : const Text(
                  'CARGAR MESES ANTERIORES',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    );
  }
}
```

// turbo
### 4. Verificar compilación

```bash
flutter analyze
```

// turbo
### 5. Ejecutar la app

```bash
flutter run
```

## Estructura de Archivos Modificados

```
lib/
├── models/
│   └── collection_history.dart  (actualizado con fromJson)
├── services/
│   └── collector_history_service.dart  (nuevo)
└── screens/
    └── collector/
        └── collector_history_screen.dart  (actualizado)
```

## Verificación Final

- [ ] Modelo `CollectionHistory` tiene factory `fromJson`
- [ ] Servicio `CollectorHistoryService` creado
- [ ] Pantalla carga datos del backend al iniciar
- [ ] Pull-to-refresh funciona
- [ ] Filtros recargan datos del backend
- [ ] Estados de loading y error se muestran correctamente
- [ ] Datos se agrupan por mes correctamente

## Notas de Implementación

1. **Sin autenticación**: Por ahora se obtienen todas las solicitudes completadas. Cuando se implemente auth, pasar el `collectorId` real.

2. **Mapeo de estados**:
   - `COMPLETED` → `CollectionStatus.completed`
   - `WAREHOUSE_RECEIVED` → `CollectionStatus.inPlant`
   - `IN_PROGRESS`, `ASSIGNED` → `CollectionStatus.inProgress`
   - `CANCELLED` → `CollectionStatus.incident`

3. **Cálculo de peso**: Se estima 20kg por panel.

4. **LotId**: Se genera a partir de los últimos 4 caracteres del UUID.

## Siguiente Paso

Considera implementar:
- Paginación en el backend y frontend
- Filtro por rango de fechas
- Detalle de recolección al hacer tap en una tarjeta
- Estadísticas del collector en el perfil
