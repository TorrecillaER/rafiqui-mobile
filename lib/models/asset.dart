enum AssetStatus {
  collected,
  warehouseReceived,
  inspecting,
  inspected,
  readyForReuse,
  refurbishing,
  listedForSale,
  reused,
  recycled,
  artCandidate,
  artMinted,
  artListedForSale,
}

class Asset {
  final String id;
  final String? nfcTagId;
  final String? qrCode;
  final String? collectionRequestId;
  final String? brand;
  final String? model;
  final AssetStatus status;
  final String? collectedById;
  final DateTime? createdAt;

  Asset({
    required this.id,
    this.nfcTagId,
    this.qrCode,
    this.collectionRequestId,
    this.brand,
    this.model,
    required this.status,
    this.collectedById,
    this.createdAt,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      id: json['id'] as String,
      nfcTagId: json['nfcTagId'] as String?,
      qrCode: json['qrCode'] as String?,
      collectionRequestId: json['collectionRequestId'] as String?,
      brand: json['brand'] as String?,
      model: json['model'] as String?,
      status: _parseStatus(json['status'] as String?),
      collectedById: json['collectedById'] as String?,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  static AssetStatus _parseStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'COLLECTED':
      case 'IN_TRANSIT':
        return AssetStatus.collected;
      case 'WAREHOUSE_RECEIVED':
        return AssetStatus.warehouseReceived;
      case 'INSPECTING':
        return AssetStatus.inspecting;
      case 'INSPECTED':
        return AssetStatus.inspected;
      case 'READY_FOR_REUSE':
        return AssetStatus.readyForReuse;
      case 'REFURBISHING':
        return AssetStatus.refurbishing;
      case 'LISTED_FOR_SALE':
        return AssetStatus.listedForSale;
      case 'REUSED':
        return AssetStatus.reused;
      case 'RECYCLED':
        return AssetStatus.recycled;
      case 'ART_CANDIDATE':
        return AssetStatus.artCandidate;
      case 'ART_MINTED':
        return AssetStatus.artMinted;
      case 'ART_LISTED_FOR_SALE':
        return AssetStatus.artListedForSale;
      default:
        return AssetStatus.collected;
    }
  }

  String get statusLabel {
    switch (status) {
      case AssetStatus.collected:
        return 'En Tránsito';
      case AssetStatus.warehouseReceived:
        return 'En Almacén';
      case AssetStatus.inspecting:
        return 'En Inspección';
      case AssetStatus.inspected:
        return 'Inspeccionado';
      case AssetStatus.readyForReuse:
        return 'Listo para Reuso';
      case AssetStatus.refurbishing:
        return 'En Reacondicionamiento';
      case AssetStatus.listedForSale:
        return 'En Venta';
      case AssetStatus.reused:
        return 'Reusado';
      case AssetStatus.recycled:
        return 'Reciclado';
      case AssetStatus.artCandidate:
        return 'Candidato a Arte';
      case AssetStatus.artMinted:
        return 'NFT Creado';
      case AssetStatus.artListedForSale:
        return 'Arte en Venta';
    }
  }
}

class CreateAssetDto {
  final String? nfcTagId;
  final String? qrCode;
  final String? collectionRequestId;
  final String? brand;
  final String? model;

  CreateAssetDto({
    this.nfcTagId,
    this.qrCode,
    this.collectionRequestId,
    this.brand,
    this.model,
  });

  Map<String, dynamic> toJson() {
    return {
      if (nfcTagId != null) 'nfcTagId': nfcTagId,
      if (qrCode != null) 'qrCode': qrCode,
      if (collectionRequestId != null) 'collectionRequestId': collectionRequestId,
      if (brand != null) 'brand': brand,
      if (model != null) 'model': model,
    };
  }
}

class RecycleCheckResult {
  final Asset? asset;
  final bool canRecycle;
  final String reason;

  RecycleCheckResult({
    this.asset,
    required this.canRecycle,
    required this.reason,
  });

  factory RecycleCheckResult.fromJson(Map<String, dynamic> json) {
    return RecycleCheckResult(
      asset: json['asset'] != null 
          ? Asset.fromJson(json['asset'] as Map<String, dynamic>) 
          : null,
      canRecycle: json['canRecycle'] as bool? ?? false,
      reason: json['reason'] as String? ?? '',
    );
  }
}
