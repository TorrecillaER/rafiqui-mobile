enum InspectionResult {
  reuse,
  recycle,
  art,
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
  final String inspectorId;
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
    required this.inspectorId,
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
      inspectorId: json['inspectorId'] as String,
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
      case 'EXCELLENT':
        return PhysicalCondition.excellent;
      case 'GOOD':
        return PhysicalCondition.good;
      case 'FAIR':
        return PhysicalCondition.fair;
      case 'POOR':
        return PhysicalCondition.poor;
      default:
        return PhysicalCondition.fair;
    }
  }

  static InspectionResult _parseResult(String? result) {
    switch (result?.toUpperCase()) {
      case 'REUSE':
        return InspectionResult.reuse;
      case 'RECYCLE':
        return InspectionResult.recycle;
      case 'ART':
        return InspectionResult.art;
      default:
        return InspectionResult.pending;
    }
  }

  String get resultLabel {
    switch (aiRecommendation) {
      case InspectionResult.reuse:
        return 'Apto para Reuso';
      case InspectionResult.recycle:
        return 'Enviar a Reciclaje';
      case InspectionResult.art:
        return 'Candidato a Arte';
      case InspectionResult.pending:
        return 'Pendiente';
    }
  }

  String get conditionLabel {
    switch (physicalCondition) {
      case PhysicalCondition.excellent:
        return 'Excelente';
      case PhysicalCondition.good:
        return 'Bueno';
      case PhysicalCondition.fair:
        return 'Regular';
      case PhysicalCondition.poor:
        return 'Malo';
    }
  }

  Inspection copyWith({
    String? id,
    String? assetId,
    String? inspectorId,
    double? measuredVoltage,
    double? measuredAmps,
    PhysicalCondition? physicalCondition,
    InspectionResult? aiRecommendation,
    InspectionResult? finalDecision,
    String? photoUrl,
    String? notes,
    DateTime? createdAt,
  }) {
    return Inspection(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      inspectorId: inspectorId ?? this.inspectorId,
      measuredVoltage: measuredVoltage ?? this.measuredVoltage,
      measuredAmps: measuredAmps ?? this.measuredAmps,
      physicalCondition: physicalCondition ?? this.physicalCondition,
      aiRecommendation: aiRecommendation ?? this.aiRecommendation,
      finalDecision: finalDecision ?? this.finalDecision,
      photoUrl: photoUrl ?? this.photoUrl,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CreateInspectionDto {
  final String assetId;
  final String inspectorId;
  final double measuredVoltage;
  final double measuredAmps;
  final String physicalCondition;
  final String? photoUrl;
  final String? notes;

  CreateInspectionDto({
    required this.assetId,
    required this.inspectorId,
    required this.measuredVoltage,
    required this.measuredAmps,
    required this.physicalCondition,
    this.photoUrl,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'assetId': assetId,
      'inspectorId': inspectorId,
      'measuredVoltage': measuredVoltage,
      'measuredAmps': measuredAmps,
      'physicalCondition': physicalCondition.toUpperCase(),
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (notes != null) 'notes': notes,
    };
  }
}
