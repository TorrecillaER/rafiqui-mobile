import 'package:flutter/foundation.dart';
import '../models/collection_request.dart';
import '../models/asset.dart';
import '../models/qr_panel_data.dart';
import '../services/collection_request_service.dart';
import '../services/asset_service.dart';

class CollectorProvider extends ChangeNotifier {
  final CollectionRequestService _requestService = CollectionRequestService();
  final AssetService _assetService = AssetService();

  List<CollectionRequest> _pendingRequests = [];
  List<CollectionRequest> _myRequests = [];
  List<Asset> _scannedAssets = [];
  CollectionRequest? _activeRequest;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<CollectionRequest> get pendingRequests => _pendingRequests;
  List<CollectionRequest> get myRequests => _myRequests;
  List<Asset> get scannedAssets => _scannedAssets;
  CollectionRequest? get activeRequest => _activeRequest;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar solicitudes pendientes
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

  // Cargar mis solicitudes asignadas
  Future<void> loadMyRequests(String collectorId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final response = await _requestService.getMyAssigned(collectorId);
    
    if (response.success && response.data != null) {
      _myRequests = response.data!;
    } else {
      _error = response.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Asignarme una solicitud
  Future<bool> assignToMe(String requestId, String collectorId) async {
    _isLoading = true;
    notifyListeners();

    final response = await _requestService.assign(requestId, collectorId);
    
    _isLoading = false;
    
    if (response.success) {
      await loadPendingRequests();
      await loadMyRequests(collectorId);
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

  // Escanear panel QR
  Future<bool> scanPanelQr(QrPanelData qrData) async {
    if (_activeRequest == null) {
      _error = 'No hay recolección activa';
      notifyListeners();
      return false;
    }

    final response = await _assetService.registerQrPanel(
      qrCode: qrData.qrCode,
      brand: qrData.brand,
      model: qrData.model,
      collectionRequestId: _activeRequest!.id,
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
      notifyListeners();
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
