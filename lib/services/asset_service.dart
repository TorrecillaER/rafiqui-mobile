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

  // Actualizar asset
  Future<ApiResponse<Asset>> update(String id, Map<String, dynamic> data) async {
    return safeCall(
      () => client.patch('/assets/$id', data: data),
      (json) => Asset.fromJson(json as Map<String, dynamic>),
    );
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

  // Registrar panel escaneado con QR
  Future<ApiResponse<Asset>> registerQrPanel({
    required String qrCode,
    required String brand,
    required String model,
    String? collectionRequestId,
  }) async {
    // Primero verificar si ya existe por qrCode
    try {
      final existing = await client.get('/assets', queryParameters: {
        'qrCode': qrCode
      });
      final List<dynamic> data = existing.data as List<dynamic>;
      if (data.isNotEmpty) {
        return ApiResponse.error('Este panel ya fue registrado', statusCode: 409);
      }
    } catch (e) {
      // Continuar si no existe
    }

    // Crear nuevo asset con qrCode
    return safeCall(
      () => client.post('/assets', data: {
        'qrCode': qrCode,
        'brand': brand,
        'model': model,
        'nfcTagId': null,
        'status': 'IN_TRANSIT',
        if (collectionRequestId != null) 'collectionRequestId': collectionRequestId,
      }),
      (json) => Asset.fromJson(json as Map<String, dynamic>),
    );
  }
}
