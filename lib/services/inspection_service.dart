import 'dart:io';
import '../models/inspection.dart';
import '../models/asset.dart';
import '../models/api_response.dart';
import '../models/publish_art_dto.dart';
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

  // Obtener todas las inspecciones
  Future<ApiResponse<List<Inspection>>> getAll() async {
    return safeCallList(
      () => client.get('/inspections'),
      (json) => Inspection.fromJson(json),
    );
  }

  // Obtener inspecciones del inspector actual
  Future<ApiResponse<List<Inspection>>> getMyInspections(String inspectorId) async {
    return safeCallList(
      () => client.get('/inspections', queryParameters: {'inspectorId': inspectorId}),
      (json) => Inspection.fromJson(json),
    );
  }

  // Obtener inspección por ID
  Future<ApiResponse<Inspection>> getById(String id) async {
    return safeCall(
      () => client.get('/inspections/$id'),
      (json) => Inspection.fromJson(json as Map<String, dynamic>),
    );
  }

  // Obtener assets pendientes de inspección
  // Estados válidos: IN_TRANSIT, WAREHOUSE_RECEIVED, INSPECTING
  Future<ApiResponse<List<Asset>>> getPendingAssets() async {
    return safeCallList(
      () => client.get('/assets', queryParameters: {'status': 'IN_TRANSIT,WAREHOUSE_RECEIVED,INSPECTING'}),
      (json) => Asset.fromJson(json),
    );
  }

  /// Buscar asset por QR Code para reacondicionamiento
  /// Solo permite paneles con estado READY_FOR_REUSE
  Future<ApiResponse<Asset?>> findAssetForRefurbishment(String qrCode) async {
    try {
      final response = await client.get('/assets', queryParameters: {'qrCode': qrCode});
      final List<dynamic> data = response.data as List<dynamic>;
      
      if (data.isEmpty) {
        return ApiResponse.error(
          'Panel no encontrado en los registros. Verifica el código QR.',
          statusCode: 404,
        );
      }
      
      final asset = Asset.fromJson(data.first as Map<String, dynamic>);
      
      // Validar que esté listo para reuso
      if (asset.status != AssetStatus.readyForReuse) {
        return ApiResponse.error(
          'Este panel no está listo para reacondicionamiento. Estado actual: ${asset.statusLabel}',
          statusCode: 400,
        );
      }
      
      // Cambiar estado a REFURBISHING
      await _updateAssetStatus(asset.id, 'REFURBISHING');
      
      return ApiResponse.success(asset);
    } catch (e) {
      return ApiResponse.error('Error al buscar panel: ${e.toString()}');
    }
  }

  /// Buscar asset por QR Code y validar para inspección
  /// Si el estado es IN_TRANSIT o WAREHOUSE_RECEIVED, lo cambia a INSPECTING
  Future<ApiResponse<Asset?>> findAssetByQrCode(String qrCode) async {
    try {
      final response = await client.get('/assets', queryParameters: {'qrCode': qrCode});
      final List<dynamic> data = response.data as List<dynamic>;
      
      if (data.isEmpty) {
        return ApiResponse.error(
          'Panel no encontrado en los registros. Verifica el código QR.',
          statusCode: 404,
        );
      }
      
      final asset = Asset.fromJson(data.first as Map<String, dynamic>);
      
      // Validar que no haya sido procesado completamente
      if (asset.status == AssetStatus.inspected || 
          asset.status == AssetStatus.reused || 
          asset.status == AssetStatus.recycled) {
        return ApiResponse.error(
          'Este panel ya ha sido inspeccionado previamente.',
          statusCode: 409,
        );
      }
      
      // Estados válidos para inspección: IN_TRANSIT, WAREHOUSE_RECEIVED, INSPECTING
      if (asset.status != AssetStatus.collected &&
          asset.status != AssetStatus.warehouseReceived &&
          asset.status != AssetStatus.inspecting) {
        return ApiResponse.error(
          'Este panel no está disponible para inspección. Estado actual: ${asset.statusLabel}',
          statusCode: 400,
        );
      }
      
      // Si está en IN_TRANSIT o WAREHOUSE_RECEIVED, cambiar a INSPECTING
      if (asset.status == AssetStatus.collected || 
          asset.status == AssetStatus.warehouseReceived) {
        await _updateAssetStatus(asset.id, 'INSPECTING');
      }
      
      return ApiResponse.success(asset);
    } catch (e) {
      return ApiResponse.error('Error al buscar panel: ${e.toString()}');
    }
  }

  // Buscar asset por NFC Tag ID en el backend
  // Valida que el panel exista y tenga un estado válido para inspección
  // Si el estado es IN_TRANSIT o WAREHOUSE_RECEIVED, lo cambia a INSPECTING
  Future<ApiResponse<Asset?>> findAssetByNfcTag(String nfcTagId) async {
    try {
      final response = await client.get('/assets', queryParameters: {'nfcTagId': nfcTagId});
      final List<dynamic> data = response.data as List<dynamic>;
      
      if (data.isEmpty) {
        return ApiResponse.error(
          'Panel no encontrado. Verifica que haya sido escaneado por un Recolector.',
          statusCode: 404,
        );
      }
      
      final asset = Asset.fromJson(data.first as Map<String, dynamic>);
      
      // Validar que no haya sido procesado completamente
      if (asset.status == AssetStatus.inspected || 
          asset.status == AssetStatus.reused || 
          asset.status == AssetStatus.recycled) {
        return ApiResponse.error(
          'Este panel ya ha sido inspeccionado previamente.',
          statusCode: 409,
        );
      }
      
      // Estados válidos para inspección: IN_TRANSIT (collected), WAREHOUSE_RECEIVED, INSPECTING
      if (asset.status != AssetStatus.collected &&
          asset.status != AssetStatus.warehouseReceived &&
          asset.status != AssetStatus.inspecting) {
        return ApiResponse.error(
          'Este panel no está disponible para inspección. Estado actual: ${asset.statusLabel}',
          statusCode: 400,
        );
      }
      
      // Si está en IN_TRANSIT o WAREHOUSE_RECEIVED, cambiar a INSPECTING
      if (asset.status == AssetStatus.collected || 
          asset.status == AssetStatus.warehouseReceived) {
        await _updateAssetStatus(asset.id, 'INSPECTING');
      }
      
      return ApiResponse.success(asset);
    } catch (e) {
      return ApiResponse.error('Error al buscar panel: ${e.toString()}');
    }
  }

  /// Actualizar estado del asset en el backend
  Future<void> _updateAssetStatus(String assetId, String newStatus) async {
    await client.patch('/assets/$assetId', data: {'status': newStatus});
  }

  // Inspeccionar asset completo (crear inspección + actualizar asset)
  Future<ApiResponse<Inspection>> inspectAsset({
    required String assetId,
    required String inspectorId,
    required double voltage,
    required double amps,
    required String condition,
    String? photoUrl,
    String? notes,
  }) async {
    final dto = CreateInspectionDto(
      assetId: assetId,
      inspectorId: inspectorId,
      measuredVoltage: voltage,
      measuredAmps: amps,
      physicalCondition: condition,
      photoUrl: photoUrl,
      notes: notes,
    );

    return create(dto);
  }

  // Estadísticas del inspector
  Future<ApiResponse<Map<String, dynamic>>> getStats(String inspectorId) async {
    return safeCall(
      () => client.get('/inspections/stats', queryParameters: {'inspectorId': inspectorId}),
      (json) => json as Map<String, dynamic>,
    );
  }

  /// Completar reacondicionamiento con datos técnicos
  /// Cambia el estado del asset a LISTED_FOR_SALE
  Future<ApiResponse<bool>> completeRefurbishment({
    required String assetId,
    String? notes,
    double? measuredPowerWatts,
    double? measuredVoltage,
    double? healthPercentage,
    double? dimensionLength,
    double? dimensionWidth,
    double? dimensionHeight,
    String? technicianId,
  }) async {
    try {
      final data = <String, dynamic>{};
      
      if (notes != null) data['notes'] = notes;
      if (measuredPowerWatts != null) data['measuredPowerWatts'] = measuredPowerWatts;
      if (measuredVoltage != null) data['measuredVoltage'] = measuredVoltage;
      if (healthPercentage != null) {
        data['healthPercentage'] = healthPercentage;
        data['capacityRetainedPercent'] = healthPercentage;
      }
      if (dimensionLength != null) data['dimensionLength'] = dimensionLength;
      if (dimensionWidth != null) data['dimensionWidth'] = dimensionWidth;
      if (dimensionHeight != null) data['dimensionHeight'] = dimensionHeight;
      if (technicianId != null) data['technicianId'] = technicianId;
      
      final response = await client.post(
        '/assets/$assetId/complete-refurbishment',
        data: data,
      );
      
      final result = response.data as Map<String, dynamic>;
      
      if (result['success'] == true) {
        return ApiResponse.success(true);
      } else {
        return ApiResponse.error(result['message'] ?? 'Error al completar reacondicionamiento');
      }
    } catch (e) {
      return ApiResponse.error('Error al completar reacondicionamiento: ${e.toString()}');
    }
  }

  /// Buscar asset candidato a arte por QR Code
  Future<ApiResponse<Asset?>> findArtCandidateByQrCode(String qrCode) async {
    try {
      print('🔍 [ArtCandidate] Llamando a /art/candidate/$qrCode');
      final response = await client.get('/art/candidate/$qrCode');
      print('🔍 [ArtCandidate] Status code: ${response.statusCode}');
      final data = response.data as Map<String, dynamic>;
      print('🔍 [ArtCandidate] Data recibida: $data');
      
      if (data['success'] != true) {
        print('❌ [ArtCandidate] Success es false');
        return ApiResponse.error(
          data['message'] as String? ?? 'Panel no es candidato a arte',
          statusCode: 400,
        );
      }
      
      if (data['asset'] == null) {
        print('❌ [ArtCandidate] Asset es null');
        return ApiResponse.error('Panel no encontrado', statusCode: 404);
      }
      
      print('✅ [ArtCandidate] Parseando asset...');
      final asset = Asset.fromJson(data['asset'] as Map<String, dynamic>);
      print('✅ [ArtCandidate] Asset parseado: ${asset.id}, status: ${asset.status}');
      return ApiResponse.success(asset);
    } catch (e, stackTrace) {
      print('❌ [ArtCandidate] Error: $e');
      print('❌ [ArtCandidate] StackTrace: $stackTrace');
      return ApiResponse.error('Error al buscar panel: ${e.toString()}');
    }
  }

  /// Publicar obra de arte
  Future<ApiResponse<PublishArtResponse>> publishArt(PublishArtDto dto) async {
    try {
      final response = await client.post('/art/publish', data: dto.toJson());
      final data = response.data as Map<String, dynamic>;
      
      final result = PublishArtResponse.fromJson(data);
      
      if (result.success) {
        return ApiResponse.success(result);
      } else {
        return ApiResponse.error(result.message, statusCode: 400);
      }
    } catch (e) {
      return ApiResponse.error('Error al publicar obra: ${e.toString()}');
    }
  }

  /// Buscar asset para reciclaje por QR Code
  /// Solo permite paneles con estado INSPECTED y recomendación RECYCLE
  Future<ApiResponse<RecycleCheckResult>> findAssetForRecycle(String qrCode) async {
    try {
      final response = await client.get('/recycle/check/$qrCode');
      final data = response.data as Map<String, dynamic>;
      
      final result = RecycleCheckResult.fromJson(data);
      
      if (result.canRecycle) {
        return ApiResponse.success(result);
      } else {
        return ApiResponse.error(result.reason, statusCode: 400);
      }
    } catch (e) {
      return ApiResponse.error('Error al buscar panel: ${e.toString()}');
    }
  }

  /// Procesar reciclaje de un panel
  Future<ApiResponse<Map<String, dynamic>>> processRecycle({
    required String assetId,
    required String operatorId,
    double panelWeightKg = 20.0,
  }) async {
    try {
      final response = await client.post('/recycle/process', data: {
        'assetId': assetId,
        'operatorId': operatorId,
        'panelWeightKg': panelWeightKg,
      });
      
      final data = response.data as Map<String, dynamic>;
      
      if (data['success'] == true) {
        return ApiResponse.success(data);
      } else {
        return ApiResponse.error(data['message'] ?? 'Error al procesar reciclaje');
      }
    } catch (e) {
      return ApiResponse.error('Error al procesar reciclaje: ${e.toString()}');
    }
  }

  /// Subir imagen de obra de arte a Cloudinary
  /// Retorna la URL de la imagen subida
  Future<ApiResponse<String>> uploadArtImage(File imageFile) async {
    try {
      print('📤 [UploadArtImage] Iniciando subida de imagen...');
      print('📤 [UploadArtImage] Archivo: ${imageFile.path}');
      
      final response = await client.uploadFile(
        '/art/upload-image',
        imageFile.path,
        fieldName: 'file',
      );

      print('📤 [UploadArtImage] Status: ${response.statusCode}');
      final data = response.data as Map<String, dynamic>;
      print('📤 [UploadArtImage] Response: $data');
      
      if (data['success'] == true && data['imageUrl'] != null) {
        final imageUrl = data['imageUrl'] as String;
        print('✅ [UploadArtImage] URL obtenida: $imageUrl');
        return ApiResponse.success(imageUrl);
      } else {
        print('❌ [UploadArtImage] Error en respuesta');
        return ApiResponse.error('Error al subir imagen');
      }
    } catch (e, stackTrace) {
      print('❌ [UploadArtImage] Exception: $e');
      print('❌ [UploadArtImage] StackTrace: $stackTrace');
      return ApiResponse.error('Error al subir imagen: ${e.toString()}');
    }
  }
}
