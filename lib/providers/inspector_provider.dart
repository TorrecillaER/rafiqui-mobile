import 'package:flutter/foundation.dart';
import '../models/inspection.dart';
import '../models/asset.dart';
import '../services/inspection_service.dart';

class InspectorProvider extends ChangeNotifier {
  final InspectionService _inspectionService = InspectionService();

  List<Asset> _pendingAssets = [];
  List<Inspection> _myInspections = [];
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
  List<Inspection> get myInspections => _myInspections;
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

    final response = await _inspectionService.getPendingAssets();
    
    if (response.success && response.data != null) {
      _pendingAssets = response.data!;
    } else {
      _error = response.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Cargar mis inspecciones
  Future<void> loadMyInspections(String inspectorId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _inspectionService.getMyInspections(inspectorId);
    
    if (response.success && response.data != null) {
      _myInspections = response.data!;
      _calculateStats();
    } else {
      _error = response.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  void _calculateStats() {
    _totalInspections = _myInspections.length;
    _reuseCount = _myInspections
        .where((i) => i.aiRecommendation == InspectionResult.reuse)
        .length;
    _recycleCount = _myInspections
        .where((i) => i.aiRecommendation == InspectionResult.recycle)
        .length;
  }

  // Seleccionar asset para inspeccionar
  void selectAsset(Asset asset) {
    _currentAsset = asset;
    notifyListeners();
  }

  // Buscar asset por NFC - consulta al backend para validar estado
  Future<bool> findAssetByNfc(String nfcTagId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _inspectionService.findAssetByNfcTag(nfcTagId);
    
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

  /// Buscar asset por QR Code - consulta al backend para validar estado
  Future<bool> findAssetByQrCode(String qrCode) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _inspectionService.findAssetByQrCode(qrCode);
    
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

  // Verificar si un panel puede ser inspeccionado
  bool canInspect(Asset asset) {
    return asset.status == AssetStatus.collected || 
           asset.status == AssetStatus.warehouseReceived;
  }

  // Realizar inspección
  Future<bool> performInspection({
    required String inspectorId,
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

    final response = await _inspectionService.inspectAsset(
      assetId: _currentAsset!.id,
      inspectorId: inspectorId,
      voltage: voltage,
      amps: amps,
      condition: condition,
      photoUrl: photoUrl,
      notes: notes,
    );

    _isLoading = false;

    if (response.success && response.data != null) {
      _lastInspection = response.data;
      // Remover de pendientes
      _pendingAssets.removeWhere((a) => a.id == _currentAsset!.id);
      _myInspections.insert(0, response.data!);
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
    notifyListeners();
  }

  // Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
