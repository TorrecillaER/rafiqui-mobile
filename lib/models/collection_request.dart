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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donorId': donorId,
      'pickupAddress': pickupAddress,
      'city': city,
      'postalCode': postalCode,
      'estimatedCount': estimatedCount,
      'panelType': panelType,
      'contactName': contactName,
      'contactPhone': contactPhone,
      'notes': notes,
      'status': status.name.toUpperCase(),
      'assignedCollectorId': assignedCollectorId,
    };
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

  // Helpers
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
