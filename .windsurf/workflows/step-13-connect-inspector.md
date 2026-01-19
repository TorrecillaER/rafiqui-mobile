---
description: Conectar pantallas de Inspector con Backend (Modelos y Servicios)
---

# Conectar Inspector con Backend - Parte 1

Este workflow crea los modelos y servicios para conectar el Inspector con el backend.

## Contexto

- **App Móvil**: Flutter en `rafiqui-operators-mobile`
- **Backend**: NestJS en `rafiqui-back` (puerto 4000)
- **Auth**: Sin autenticación por ahora (preparado para futuro)
- **Endpoints**:
  - `GET /assets` - Listar assets pendientes de inspección
  - `POST /inspections` - Crear inspección
  - `GET /inspections` - Listar inspecciones

## Nota sobre Autenticación

Este workflow NO requiere autenticación. Los endpoints devuelven la misma información para todos los usuarios móviles.

**Preparación para Auth Futuro:**
- El modelo Inspection incluye campo `inspectorId`
- Los servicios aceptan parámetros opcionales de userId
- Cuando se implemente auth, solo hay que pasar el userId real

## Regla de Negocio Importante

**Un panel solo puede ser inspeccionado si:**
1. Existe en la base de datos (fue escaneado por un Recolector)
2. Tiene status `COLLECTED` o `WAREHOUSE_RECEIVED`
3. NO ha sido inspeccionado previamente

Si el Inspector escanea un código QR/NFC de un panel que no cumple estas condiciones, debe mostrar un error apropiado.

## Pasos

### 1. Crear modelo de Inspection

Crear `lib/models/inspection.dart`:

```dart
enum InspectionResult {
  reuse,
  recycle,
  pending,
}

enum PhysicalCondition {
  excellent,
  good,
  fair,
  poor,
}

class Inspection {
  final String id;
  final String assetId;
  final String? inspectorId;
  final double measuredVoltage;
  final double measuredAmps;
  final PhysicalCondition physicalCondition;
  final InspectionResult aiRecommendation;
  final InspectionResult? finalDecision;
  final String? photoUrl;
  final String? notes;
  final DateTime createdAt;

  Inspection({
    required this.id,
    required this.assetId,
    this.inspectorId,
    required this.measuredVoltage,
    required this.measuredAmps,
    required this.physicalCondition,
    required this.aiRecommendation,
    this.finalDecision,
    this.photoUrl,
    this.notes,
    required this.createdAt,
  });

  factory Inspection.fromJson(Map<String, dynamic> json) {
    return Inspection(
      id: json['id'] as String,
      assetId: json['assetId'] as String,
      inspectorId: json['inspectorId'] as String?,
      measuredVoltage: (json['measuredVoltage'] as num).toDouble(),
      measuredAmps: (json['measuredAmps'] as num).toDouble(),
      physicalCondition: _parseCondition(json['physicalCondition'] as String?),
      aiRecommendation: _parseResult(json['aiRecommendation'] as String?),
      finalDecision: json['finalDecision'] != null 
          ? _parseResult(json['finalDecision'] as String?) 
          : null,
      photoUrl: json['photoUrl'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  static PhysicalCondition _parseCondition(String? condition) {
    switch (condition?.toUpperCase()) {
      case 'EXCELLENT': return PhysicalCondition.excellent;
      case 'GOOD': return PhysicalCondition.good;
      case 'FAIR': return PhysicalCondition.fair;
      case 'POOR': return PhysicalCondition.poor;
      default: return PhysicalCondition.fair;
    }
  }

  static InspectionResult _parseResult(String? result) {
    switch (result?.toUpperCase()) {
      case 'REUSE': return InspectionResult.reuse;
      case 'RECYCLE': return InspectionResult.recycle;
      default: return InspectionResult.pending;
    }
  }

  String get resultLabel {
    switch (aiRecommendation) {
      case InspectionResult.reuse: return 'Apto para Reuso';
      case InspectionResult.recycle: return 'Enviar a Reciclaje';
      case InspectionResult.pending: return 'Pendiente';
    }
  }

  String get conditionLabel {
    switch (physicalCondition) {
      case PhysicalCondition.excellent: return 'Excelente';
      case PhysicalCondition.good: return 'Bueno';
      case PhysicalCondition.fair: return 'Regular';
      case PhysicalCondition.poor: return 'Malo';
    }
  }
}

class CreateInspectionDto {
  final String assetId;
  final double measuredVoltage;
  final double measuredAmps;
  final String physicalCondition;
  final String? photoUrl;
  final String? notes;

  CreateInspectionDto({
    required this.assetId,
    required this.measuredVoltage,
    required this.measuredAmps,
    required this.physicalCondition,
    this.photoUrl,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'assetId': assetId,
      'measuredVoltage': measuredVoltage,
      'measuredAmps': measuredAmps,
      'physicalCondition': physicalCondition.toUpperCase(),
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (notes != null) 'notes': notes,
      // TODO: Cuando se implemente auth, agregar: 'inspectorId': userId
    };
  }
}
```

### 2. Crear servicio de Inspections

Crear `lib/services/inspection_service.dart`:

```dart
import '../models/inspection.dart';
import '../models/asset.dart';
import '../models/api_response.dart';
import 'base_service.dart';

class InspectionService extends BaseService {
  static final InspectionService _instance = InspectionService._internal();
  factory InspectionService() => _instance;
  InspectionService._internal();

  // Crear inspección
  Future<ApiResponse<Inspection>> create(CreateInspectionDto dto) async {
    return safeCall(
      () => client.post('/inspections', data: dto.toJson()),
      (json) => Inspection.fromJson(json as Map<String, dynamic>),
    );
  }

  // Obtener todas las inspecciones (sin filtro de usuario)
  Future<ApiResponse<List<Inspection>>> getAll() async {
    return safeCallList(
      () => client.get('/inspections'),
      (json) => Inspection.fromJson(json),
    );
  }

  // Obtener assets pendientes de inspección
  // Solo paneles que fueron recolectados pero no inspeccionados
  Future<ApiResponse<List<Asset>>> getPendingAssets() async {
    return safeCallList(
      () => client.get('/assets', queryParameters: {
        'status': 'COLLECTED,WAREHOUSE_RECEIVED'
      }),
      (json) => Asset.fromJson(json),
    );
  }

  /// Buscar asset por NFC Tag ID y validar que puede ser inspeccionado
  /// 
  /// Retorna error si:
  /// - El panel no existe (no fue escaneado por Recolector)
  /// - El panel ya fue inspeccionado
  /// - El panel no tiene status válido para inspección
  Future<ApiResponse<Asset?>> findAndValidateAsset(String nfcTagId) async {
    try {
      final response = await client.get('/assets', queryParameters: {
        'nfcTagId': nfcTagId
      });
      final List<dynamic> data = response.data as List<dynamic>;
      
      // Caso 1: Panel no existe
      if (data.isEmpty) {
        return ApiResponse.error(
          'Panel no encontrado. Verifica que haya sido escaneado por un Recolector.',
          statusCode: 404,
        );
      }
      
      final asset = Asset.fromJson(data.first as Map<String, dynamic>);
      
      // Caso 2: Panel ya fue inspeccionado o procesado
      if (asset.status == AssetStatus.inspected || 
          asset.status == AssetStatus.reused || 
          asset.status == AssetStatus.recycled) {
        return ApiResponse.error(
          'Este panel ya fue inspeccionado.',
          statusCode: 409,
        );
      }
      
      // Caso 3: Panel no tiene status válido para inspección
      if (asset.status != AssetStatus.collected && 
          asset.status != AssetStatus.warehouseReceived) {
        return ApiResponse.error(
          'Este panel aún no ha sido recolectado. Estado: ${asset.statusLabel}',
          statusCode: 400,
        );
      }
      
      // OK: Panel válido para inspección
      return ApiResponse.success(asset);
    } catch (e) {
      return ApiResponse.error('Error al buscar panel: ${e.toString()}');
    }
  }

  // Inspeccionar asset
  Future<ApiResponse<Inspection>> inspectAsset({
    required String assetId,
    required double voltage,
    required double amps,
    required String condition,
    String? photoUrl,
    String? notes,
  }) async {
    final dto = CreateInspectionDto(
      assetId: assetId,
      measuredVoltage: voltage,
      measuredAmps: amps,
      physicalCondition: condition,
      photoUrl: photoUrl,
      notes: notes,
    );
    return create(dto);
  }
}
```

### 3. Crear Provider para estado del Inspector

Crear `lib/providers/inspector_provider.dart`:

```dart
import 'package:flutter/foundation.dart';
import '../models/inspection.dart';
import '../models/asset.dart';
import '../services/inspection_service.dart';

class InspectorProvider extends ChangeNotifier {
  final InspectionService _service = InspectionService();

  List<Asset> _pendingAssets = [];
  List<Inspection> _inspections = [];
  Asset? _currentAsset;
  Inspection? _lastInspection;
  bool _isLoading = false;
  String? _error;

  // Estadísticas
  int _totalInspections = 0;
  int _reuseCount = 0;
  int _recycleCount = 0;

  // Getters
  List<Asset> get pendingAssets => _pendingAssets;
  List<Inspection> get inspections => _inspections;
  Asset? get currentAsset => _currentAsset;
  Inspection? get lastInspection => _lastInspection;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalInspections => _totalInspections;
  int get reuseCount => _reuseCount;
  int get recycleCount => _recycleCount;

  // Cargar assets pendientes de inspección
  Future<void> loadPendingAssets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _service.getPendingAssets();
    
    if (response.success && response.data != null) {
      _pendingAssets = response.data!;
    } else {
      _error = response.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Cargar inspecciones (todas, sin filtro de usuario)
  Future<void> loadInspections() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _service.getAll();
    
    if (response.success && response.data != null) {
      _inspections = response.data!;
      _calculateStats();
    } else {
      _error = response.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Cargar todo
  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final results = await Future.wait([
      _service.getPendingAssets(),
      _service.getAll(),
    ]);

    if (results[0].success) {
      _pendingAssets = (results[0] as ApiResponse<List<Asset>>).data ?? [];
    }
    if (results[1].success) {
      _inspections = (results[1] as ApiResponse<List<Inspection>>).data ?? [];
      _calculateStats();
    }

    _isLoading = false;
    notifyListeners();
  }

  void _calculateStats() {
    _totalInspections = _inspections.length;
    _reuseCount = _inspections
        .where((i) => i.aiRecommendation == InspectionResult.reuse)
        .length;
    _recycleCount = _inspections
        .where((i) => i.aiRecommendation == InspectionResult.recycle)
        .length;
  }

  // Seleccionar asset de la lista
  void selectAsset(Asset asset) {
    _currentAsset = asset;
    _error = null;
    notifyListeners();
  }

  // Buscar asset por NFC (valida en backend)
  Future<bool> findAssetByNfc(String nfcTagId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _service.findAndValidateAsset(nfcTagId);
    
    _isLoading = false;

    if (response.success && response.data != null) {
      _currentAsset = response.data;
      notifyListeners();
      return true;
    } else {
      _error = response.error ?? 'Panel no encontrado';
      notifyListeners();
      return false;
    }
  }

  // Realizar inspección
  Future<bool> performInspection({
    required double voltage,
    required double amps,
    required String condition,
    String? photoUrl,
    String? notes,
  }) async {
    if (_currentAsset == null) {
      _error = 'No hay panel seleccionado';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    final response = await _service.inspectAsset(
      assetId: _currentAsset!.id,
      voltage: voltage,
      amps: amps,
      condition: condition,
      photoUrl: photoUrl,
      notes: notes,
    );

    _isLoading = false;

    if (response.success && response.data != null) {
      _lastInspection = response.data;
      _pendingAssets.removeWhere((a) => a.id == _currentAsset!.id);
      _inspections.insert(0, response.data!);
      _calculateStats();
      _currentAsset = null;
      notifyListeners();
      return true;
    } else {
      _error = response.error;
      notifyListeners();
      return false;
    }
  }

  // Limpiar selección
  void clearSelection() {
    _currentAsset = null;
    _lastInspection = null;
    _error = null;
    notifyListeners();
  }

  // Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
```

// turbo
### 4. Verificar modelos y servicios

```bash
flutter analyze lib/models/inspection.dart
flutter analyze lib/services/inspection_service.dart
flutter analyze lib/providers/inspector_provider.dart
```

## Estructura de Archivos

```
lib/
├── models/
│   └── inspection.dart
├── services/
│   └── inspection_service.dart
└── providers/
    └── inspector_provider.dart
```

## Verificación

- [ ] Modelo Inspection creado
- [ ] CreateInspectionDto sin campo inspectorId obligatorio
- [ ] InspectionService con validación de estado del panel
- [ ] InspectorProvider con manejo de errores
- [ ] findAndValidateAsset valida los 3 casos de error

## Flujo de Validación

```
Inspector escanea NFC
        │
        ▼
¿Panel existe en BD?
        │
   NO ──┼── SÍ
   │         │
   ▼         ▼
Error:   ¿Status válido?
"No      (COLLECTED o WAREHOUSE_RECEIVED)
encontrado"    │
          NO ──┼── SÍ
          │         │
          ▼         ▼
       Error:    Permitir
       "Ya fue   inspección
       inspeccionado"
       o "No recolectado"
```

## Siguiente Paso

Continúa con `/step-14-inspector-ui` para crear las pantallas del Inspector.
