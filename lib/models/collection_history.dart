import 'package:flutter/material.dart';

enum CollectionStatus {
  completed,   // COMPLETADO
  inPlant,     // EN PLANTA (WAREHOUSE_RECEIVED)
  incident,    // INCIDENCIA
  inProgress,  // EN PROGRESO
  assigned,    // ASIGNADA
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
      case CollectionStatus.assigned:
        return 'ASIGNADA';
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
      case CollectionStatus.assigned:
        return const Color(0xFF8B5CF6); // Purple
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
      case CollectionStatus.assigned:
        return const Color(0xFF8B5CF6).withValues(alpha: 0.1);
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
    
    final weightKg = actualCount * 20;
    final weightTons = (weightKg / 1000).toStringAsFixed(1);
    
    final id = json['id'] as String;
    final lotId = 'RFK-${id.substring(id.length - 4).toUpperCase()}';
    
    final panelInfo = '$actualCount Paneles • $weightTons Toneladas';
    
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
      case CollectionStatus.assigned:
        resultInfo = 'Pendiente de recolección';
        break;
    }
    
    final city = json['city'] as String? ?? '';
    final pickupAddress = json['pickupAddress'] as String? ?? '';
    final location = city.isNotEmpty ? '$pickupAddress, $city' : pickupAddress;
    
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
        return CollectionStatus.inProgress;
      case 'ASSIGNED':
        return CollectionStatus.assigned;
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
