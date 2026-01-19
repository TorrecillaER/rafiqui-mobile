---
description: Conectar pantallas de Recolector con Backend
---

# Conectar Recolector con Backend

Este workflow conecta las pantallas del Recolector con los endpoints reales del backend.

## Contexto

- **App Móvil**: Flutter en `rafiqui-operators-mobile`
- **Backend**: NestJS en `rafiqui-back` (puerto 4000)
- **Auth**: Sin autenticación por ahora (preparado para futuro)
- **Endpoints**:
  - `GET /collection-requests` - Listar solicitudes de recolección
  - `PATCH /collection-requests/:id` - Actualizar estado de solicitud
  - `POST /assets` - Registrar panel escaneado
  - `GET /assets` - Listar assets

## Nota sobre Autenticación

Este workflow NO requiere autenticación. Los endpoints devuelven la misma información para todos los usuarios móviles.

**Preparación para Auth Futuro:**
- Los modelos incluyen campos `assignedCollectorId` y `collectedById`
- Los servicios aceptan parámetros opcionales de userId
- Cuando se implemente auth, solo hay que pasar el userId real en lugar de null

## Pasos

### 1. Crear modelo de CollectionRequest

Crear `lib/models/collection_request.dart`:

```dart
enum CollectionStatus {
  pending,
  assigned,
  inProgress,
  completed,
  cancelled,
}

class CollectionRequest {
  final String id;
  final String? donorId;
  final String pickupAddress;
  final String city;
  final String postalCode;
  final int estimatedCount;
  final String panelType;
  final String contactName;
  final String contactPhone;
  final String? notes;
  final CollectionStatus status;
  final String? assignedCollectorId;
  final DateTime createdAt;
  final DateTime? completedAt;

  CollectionRequest({
    required this.id,
    this.donorId,
    required this.pickupAddress,
    required this.city,
    required this.postalCode,
    required this.estimatedCount,
    required this.panelType,
    required this.contactName,
    required this.contactPhone,
    this.notes,
    required this.status,
    this.assignedCollectorId,
    required this.createdAt,
    this.completedAt,
  });

  factory CollectionRequest.fromJson(Map<String, dynamic> json) {
    return CollectionRequest(
      id: json['id'] as String,
      donorId: json['donorId'] as String?,
      pickupAddress: json['pickupAddress'] as String,
      city: json['city'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      estimatedCount: json['estimatedCount'] as int? ?? 0,
      panelType: json['panelType'] as String? ?? 'residential',
      contactName: json['contactName'] as String? ?? '',
      contactPhone: json['contactPhone'] as String? ?? '',
      notes: json['notes'] as String?,
      status: _parseStatus(json['status'] as String?),
      assignedCollectorId: json['assignedCollectorId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt'] as String) 
          : null,
    );
  }

  static CollectionStatus _parseStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'PENDING':
        return CollectionStatus.pending;
      case 'ASSIGNED':
        return CollectionStatus.assigned;
      case 'IN_PROGRESS':
        return CollectionStatus.inProgress;
      case 'COMPLETED':
        return CollectionStatus.completed;
      case 'CANCELLED':
        return CollectionStatus.cancelled;
      default:
        return CollectionStatus.pending;
    }
  }

  String get statusLabel {
    switch (status) {
      case CollectionStatus.pending:
        return 'Pendiente';
      case CollectionStatus.assigned:
        return 'Asignada';
      case CollectionStatus.inProgress:
        return 'En Progreso';
      case CollectionStatus.completed:
        return 'Completada';
      case CollectionStatus.cancelled:
        return 'Cancelada';
    }
  }

  String get fullAddress => '$pickupAddress, $city $postalCode';
}
```

### 2. Crear modelo de Asset

Crear `lib/models/asset.dart`:

```dart
enum AssetStatus {
  collected,
  warehouseReceived,
  inspected,
  reused,
  recycled,
}

class Asset {
  final String id;
  final String? nfcTagId;
  final String? collectionRequestId;
  final String? brand;
  final String? model;
  final AssetStatus status;
  final String? collectedById;
  final DateTime createdAt;

  Asset({
    required this.id,
    this.nfcTagId,
    this.collectionRequestId,
    this.brand,
    this.model,
    required this.status,
    this.collectedById,
    required this.createdAt,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      id: json['id'] as String,
      nfcTagId: json['nfcTagId'] as String?,
      collectionRequestId: json['collectionRequestId'] as String?,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      status: _parseStatus(json['status'] as String?),
      collectedById: json['collectedById'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  static AssetStatus _parseStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'COLLECTED':
        return AssetStatus.collected;
      case 'WAREHOUSE_RECEIVED':
        return AssetStatus.warehouseReceived;
      case 'INSPECTED':
        return AssetStatus.inspected;
      case 'REUSED':
        return AssetStatus.reused;
      case 'RECYCLED':
        return AssetStatus.recycled;
      default:
        return AssetStatus.collected;
    }
  }

  String get statusLabel {
    switch (status) {
      case AssetStatus.collected:
        return 'Recolectado';
      case AssetStatus.warehouseReceived:
        return 'En Almacén';
      case AssetStatus.inspected:
        return 'Inspeccionado';
      case AssetStatus.reused:
        return 'Reusado';
      case AssetStatus.recycled:
        return 'Reciclado';
    }
  }
}

class CreateAssetDto {
  final String nfcTagId;
  final String? collectionRequestId;
  final String? brand;
  final String? model;

  CreateAssetDto({
    required this.nfcTagId,
    this.collectionRequestId,
    this.brand,
    this.model,
  });

  Map<String, dynamic> toJson() {
    return {
      'nfcTagId': nfcTagId,
      if (collectionRequestId != null) 'collectionRequestId': collectionRequestId,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
    };
  }
}
```

### 3. Crear servicio de Collection Requests

Crear `lib/services/collection_request_service.dart`:

```dart
import '../models/collection_request.dart';
import '../models/api_response.dart';
import 'base_service.dart';

class CollectionRequestService extends BaseService {
  static final CollectionRequestService _instance = CollectionRequestService._internal();
  factory CollectionRequestService() => _instance;
  CollectionRequestService._internal();

  // Obtener todas las solicitudes (sin filtro de usuario)
  Future<ApiResponse<List<CollectionRequest>>> getAll() async {
    return safeCallList(
      () => client.get('/collection-requests'),
      (json) => CollectionRequest.fromJson(json),
    );
  }

  // Obtener solicitudes pendientes (disponibles para cualquier recolector)
  Future<ApiResponse<List<CollectionRequest>>> getPending() async {
    return safeCallList(
      () => client.get('/collection-requests', queryParameters: {'status': 'PENDING'}),
      (json) => CollectionRequest.fromJson(json),
    );
  }

  // Obtener solicitudes asignadas o en progreso (todas, sin filtro de usuario)
  // TODO: Cuando se implemente auth, filtrar por collectorId
  Future<ApiResponse<List<CollectionRequest>>> getAssigned() async {
    return safeCallList(
      () => client.get('/collection-requests', queryParameters: {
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

  // Asignar solicitud (sin validación de usuario por ahora)
  Future<ApiResponse<CollectionRequest>> assign(String id) async {
    return safeCall(
      () => client.patch('/collection-requests/$id', data: {
        'status': 'ASSIGNED',
        // TODO: Cuando se implemente auth, agregar: 'assignedCollectorId': userId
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
```

### 4. Crear servicio de Assets

Crear `lib/services/asset_service.dart`:

```dart
import '../models/asset.dart';
import '../models/api_response.dart';
import 'base_service.dart';

class AssetService extends BaseService {
  static final AssetService _instance = AssetService._internal();
  factory AssetService() => _instance;
  AssetService._internal();

  // Registrar nuevo asset (panel escaneado)
  Future<ApiResponse<Asset>> create(CreateAssetDto dto) async {
    return safeCall(
      () => client.post('/assets', data: dto.toJson()),
      (json) => Asset.fromJson(json as Map<String, dynamic>),
    );
  }

  // Obtener todos los assets
  Future<ApiResponse<List<Asset>>> getAll() async {
    return safeCallList(
      () => client.get('/assets'),
      (json) => Asset.fromJson(json),
    );
  }

  // Obtener assets por solicitud de recolección
  Future<ApiResponse<List<Asset>>> getByCollectionRequest(String requestId) async {
    return safeCallList(
      () => client.get('/assets', queryParameters: {'collectionRequestId': requestId}),
      (json) => Asset.fromJson(json),
    );
  }

  // Buscar asset por NFC Tag ID
  Future<ApiResponse<Asset?>> findByNfcTag(String nfcTagId) async {
    try {
      final response = await client.get('/assets', queryParameters: {'nfcTagId': nfcTagId});
      final List<dynamic> data = response.data as List<dynamic>;
      if (data.isEmpty) {
        return ApiResponse.success(null);
      }
      return ApiResponse.success(Asset.fromJson(data.first as Map<String, dynamic>));
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  // Registrar panel escaneado con NFC
  Future<ApiResponse<Asset>> registerScannedPanel({
    required String nfcTagId,
    String? collectionRequestId,
    String? brand,
    String? model,
  }) async {
    // Primero verificar si ya existe
    final existing = await findByNfcTag(nfcTagId);
    if (existing.success && existing.data != null) {
      return ApiResponse.error('Este panel ya fue registrado', statusCode: 409);
    }

    // Crear nuevo asset
    return create(CreateAssetDto(
      nfcTagId: nfcTagId,
      collectionRequestId: collectionRequestId,
      brand: brand,
      model: model,
    ));
  }
}
```

### 5. Crear Provider para estado del Recolector

Crear `lib/providers/collector_provider.dart`:

```dart
import 'package:flutter/foundation.dart';
import '../models/collection_request.dart';
import '../models/asset.dart';
import '../services/collection_request_service.dart';
import '../services/asset_service.dart';

class CollectorProvider extends ChangeNotifier {
  final CollectionRequestService _requestService = CollectionRequestService();
  final AssetService _assetService = AssetService();

  List<CollectionRequest> _pendingRequests = [];
  List<CollectionRequest> _assignedRequests = [];
  List<Asset> _scannedAssets = [];
  CollectionRequest? _activeRequest;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<CollectionRequest> get pendingRequests => _pendingRequests;
  List<CollectionRequest> get assignedRequests => _assignedRequests;
  List<Asset> get scannedAssets => _scannedAssets;
  CollectionRequest? get activeRequest => _activeRequest;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar solicitudes pendientes (disponibles para tomar)
  Future<void> loadPendingRequests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _requestService.getPending();
    
    if (response.success && response.data != null) {
      _pendingRequests = response.data!;
    } else {
      _error = response.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Cargar solicitudes asignadas (sin filtro de usuario por ahora)
  Future<void> loadAssignedRequests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _requestService.getAssigned();
    
    if (response.success && response.data != null) {
      _assignedRequests = response.data!;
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
      _requestService.getPending(),
      _requestService.getAssigned(),
    ]);

    if (results[0].success) {
      _pendingRequests = results[0].data ?? [];
    }
    if (results[1].success) {
      _assignedRequests = results[1].data ?? [];
    }

    _isLoading = false;
    notifyListeners();
  }

  // Asignar solicitud
  Future<bool> assignRequest(String requestId) async {
    _isLoading = true;
    notifyListeners();

    final response = await _requestService.assign(requestId);
    
    _isLoading = false;
    
    if (response.success) {
      await loadAll();
      return true;
    } else {
      _error = response.error;
      notifyListeners();
      return false;
    }
  }

  // Iniciar recolección
  Future<bool> startCollection(String requestId) async {
    final response = await _requestService.startCollection(requestId);
    
    if (response.success && response.data != null) {
      _activeRequest = response.data;
      _scannedAssets = [];
      notifyListeners();
      return true;
    } else {
      _error = response.error;
      notifyListeners();
      return false;
    }
  }

  // Escanear panel
  Future<bool> scanPanel(String nfcTagId, {String? brand, String? model}) async {
    if (_activeRequest == null) {
      _error = 'No hay recolección activa';
      notifyListeners();
      return false;
    }

    final response = await _assetService.registerScannedPanel(
      nfcTagId: nfcTagId,
      collectionRequestId: _activeRequest!.id,
      brand: brand,
      model: model,
    );

    if (response.success && response.data != null) {
      _scannedAssets.add(response.data!);
      notifyListeners();
      return true;
    } else {
      _error = response.error;
      notifyListeners();
      return false;
    }
  }

  // Completar recolección
  Future<bool> completeCollection() async {
    if (_activeRequest == null) return false;

    final response = await _requestService.complete(_activeRequest!.id);
    
    if (response.success) {
      _activeRequest = null;
      _scannedAssets = [];
      await loadAll();
      return true;
    } else {
      _error = response.error;
      notifyListeners();
      return false;
    }
  }

  // Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
```

### 6. Actualizar pantalla de Home del Recolector

Modificar `lib/screens/collector/collector_home_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/collector_provider.dart';
import '../../models/collection_request.dart';
import '../../theme/app_colors.dart';

class CollectorHomeScreen extends StatefulWidget {
  const CollectorHomeScreen({super.key});

  @override
  State<CollectorHomeScreen> createState() => _CollectorHomeScreenState();
}

class _CollectorHomeScreenState extends State<CollectorHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CollectorProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recolector'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<CollectorProvider>().loadAll(),
          ),
        ],
      ),
      body: Consumer<CollectorProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return _buildErrorView(provider);
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadAll(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Mis Recolecciones Asignadas
                if (provider.assignedRequests.isNotEmpty) ...[
                  const Text(
                    'Mis Recolecciones',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...provider.assignedRequests.map((r) => _buildRequestCard(r, isAssigned: true)),
                  const SizedBox(height: 24),
                ],

                // Solicitudes Disponibles
                const Text(
                  'Solicitudes Disponibles',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                
                if (provider.pendingRequests.isEmpty)
                  _buildEmptyState()
                else
                  ...provider.pendingRequests.map((r) => _buildRequestCard(r)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorView(CollectorProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(provider.error!, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              provider.clearError();
              provider.loadAll();
            },
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.inbox, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text('No hay solicitudes pendientes'),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(CollectionRequest request, {bool isAssigned = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusRow(request),
            const SizedBox(height: 12),
            _buildAddressRow(request),
            const SizedBox(height: 8),
            _buildContactRow(request),
            const SizedBox(height: 16),
            _buildActionButton(request, isAssigned),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(CollectionRequest request) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(request.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            request.statusLabel,
            style: TextStyle(
              color: _getStatusColor(request.status),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Spacer(),
        Text(
          '${request.estimatedCount} paneles',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildAddressRow(CollectionRequest request) {
    return Row(
      children: [
        const Icon(Icons.location_on, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Expanded(child: Text(request.fullAddress, style: const TextStyle(fontSize: 14))),
      ],
    );
  }

  Widget _buildContactRow(CollectionRequest request) {
    return Row(
      children: [
        const Icon(Icons.person, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text(request.contactName),
        const SizedBox(width: 16),
        const Icon(Icons.phone, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text(request.contactPhone),
      ],
    );
  }

  Widget _buildActionButton(CollectionRequest request, bool isAssigned) {
    if (isAssigned) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _startCollection(request),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Iniciar Recolección'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _assignRequest(request),
        icon: const Icon(Icons.assignment_ind),
        label: const Text('Tomar Solicitud'),
      ),
    );
  }

  Color _getStatusColor(CollectionStatus status) {
    switch (status) {
      case CollectionStatus.pending: return Colors.orange;
      case CollectionStatus.assigned: return Colors.blue;
      case CollectionStatus.inProgress: return Colors.purple;
      case CollectionStatus.completed: return Colors.green;
      case CollectionStatus.cancelled: return Colors.red;
    }
  }

  Future<void> _assignRequest(CollectionRequest request) async {
    final provider = context.read<CollectorProvider>();
    final success = await provider.assignRequest(request.id);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Solicitud asignada correctamente')),
      );
    }
  }

  Future<void> _startCollection(CollectionRequest request) async {
    final provider = context.read<CollectorProvider>();
    final success = await provider.startCollection(request.id);
    
    if (success && mounted) {
      Navigator.pushNamed(context, '/collector/scan');
    }
  }
}
```

### 7. Registrar Provider en main.dart

Actualizar `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_client.dart';
import 'providers/collector_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // No cargamos token porque no hay auth por ahora
  // await ApiClient.instance.loadToken();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CollectorProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
```

// turbo
### 8. Verificar

```bash
flutter pub get
flutter analyze
flutter run
```

## Estructura de Archivos

```
lib/
├── models/
│   ├── collection_request.dart
│   └── asset.dart
├── services/
│   ├── collection_request_service.dart
│   └── asset_service.dart
└── providers/
    └── collector_provider.dart
```

## Verificación Final

- [ ] Modelo CollectionRequest creado
- [ ] Modelo Asset creado
- [ ] CollectionRequestService sin filtro de usuario
- [ ] AssetService con registro de paneles
- [ ] CollectorProvider para estado
- [ ] Home del Recolector muestra todas las solicitudes
- [ ] Asignar solicitud funciona (sin validación de usuario)
- [ ] Iniciar recolección funciona

## Preparación para Auth Futuro

Cuando se implemente autenticación:

1. En `CollectionRequestService.getAssigned()`: agregar filtro `assignedCollectorId`
2. En `CollectionRequestService.assign()`: agregar `assignedCollectorId` al body
3. En `AssetService.create()`: agregar `collectedById` al DTO
4. En `CollectorProvider`: recibir userId del AuthProvider

## Siguiente Paso

Continúa con `/step-13-connect-inspector` para conectar las pantallas del Inspector con el backend.
