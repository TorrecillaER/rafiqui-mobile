import 'package:flutter/material.dart';

enum InspectionResult {
  recycling,    // Reciclaje
  reuse,        // Reutilización/Reuso
  art,          // Arte/Potencial Artístico
}

extension InspectionResultExtension on InspectionResult {
  String get displayName {
    switch (this) {
      case InspectionResult.recycling:
        return 'RECICLAJE';
      case InspectionResult.reuse:
        return 'REUTILIZACIÓN';
      case InspectionResult.art:
        return 'ARTE';
    }
  }

  String get shortName {
    switch (this) {
      case InspectionResult.recycling:
        return 'Reciclaje';
      case InspectionResult.reuse:
        return 'Reuso Directo';
      case InspectionResult.art:
        return 'Potencial Artístico';
    }
  }

  Color get color {
    switch (this) {
      case InspectionResult.recycling:
        return const Color(0xFF93E1D8); // Tiffany Blue
      case InspectionResult.reuse:
        return const Color(0xFF10B981); // Green
      case InspectionResult.art:
        return const Color(0xFFE6086A); // Primary Pink
    }
  }

  IconData get icon {
    switch (this) {
      case InspectionResult.recycling:
        return Icons.recycling;
      case InspectionResult.reuse:
        return Icons.autorenew;
      case InspectionResult.art:
        return Icons.palette;
    }
  }
}

class InspectorStats {
  final int recyclingCount;
  final int reuseCount;
  final int artCount;
  final double monthlyGoalProgress;
  final String impactMessage;
  final String impactHighlight;
  final String inspectorName;
  final String stationId;

  InspectorStats({
    required this.recyclingCount,
    required this.reuseCount,
    required this.artCount,
    required this.monthlyGoalProgress,
    required this.impactMessage,
    required this.impactHighlight,
    this.inspectorName = 'Inspector',
    this.stationId = '#01',
  });

  factory InspectorStats.fromJson(Map<String, dynamic> json) {
    return InspectorStats(
      recyclingCount: json['recyclingCount'] as int? ?? 0,
      reuseCount: json['reuseCount'] as int? ?? 0,
      artCount: json['artCount'] as int? ?? 0,
      monthlyGoalProgress: (json['monthlyGoalProgress'] as num?)?.toDouble() ?? 0.0,
      impactMessage: json['impactMessage'] as String? ?? 'Contribuyendo al medio ambiente.',
      impactHighlight: json['impactHighlight'] as String? ?? '0 paneles',
      inspectorName: json['inspectorName'] as String? ?? 'Inspector',
      stationId: json['stationId'] as String? ?? '#01',
    );
  }

  int get totalInspected => recyclingCount + reuseCount + artCount;
}

enum RecentInspectionStatus {
  approved,   // Aprobado
  rejected,   // Rechazado
  inReview,   // En Revisión
}

extension RecentInspectionStatusExtension on RecentInspectionStatus {
  String get displayName {
    switch (this) {
      case RecentInspectionStatus.approved:
        return 'APROBADO';
      case RecentInspectionStatus.rejected:
        return 'RECHAZADO';
      case RecentInspectionStatus.inReview:
        return 'EN REVISIÓN';
    }
  }

  Color get color {
    switch (this) {
      case RecentInspectionStatus.approved:
        return const Color(0xFF10B981);
      case RecentInspectionStatus.rejected:
        return const Color(0xFFEF4444);
      case RecentInspectionStatus.inReview:
        return const Color(0xFFF59E0B);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case RecentInspectionStatus.approved:
        return const Color(0xFF10B981).withValues(alpha: 0.1);
      case RecentInspectionStatus.rejected:
        return const Color(0xFFEF4444).withValues(alpha: 0.1);
      case RecentInspectionStatus.inReview:
        return const Color(0xFFF59E0B).withValues(alpha: 0.1);
    }
  }

  IconData get icon {
    switch (this) {
      case RecentInspectionStatus.approved:
        return Icons.check_circle;
      case RecentInspectionStatus.rejected:
        return Icons.cancel;
      case RecentInspectionStatus.inReview:
        return Icons.pending;
    }
  }
}

class RecentInspection {
  final String id;
  final String panelId;
  final String panelType;
  final RecentInspectionStatus status;
  final String result;
  final DateTime inspectedAt;

  RecentInspection({
    required this.id,
    required this.panelType,
    required this.status,
    required this.inspectedAt,
    this.panelId = '',
    this.result = 'REUSE',
  });

  factory RecentInspection.fromJson(Map<String, dynamic> json) {
    return RecentInspection(
      id: json['id'] as String? ?? '',
      panelId: json['panelId'] as String? ?? '',
      panelType: json['panelType'] as String? ?? 'Panel Solar',
      status: _parseStatus(json['status'] as String?),
      result: json['result'] as String? ?? 'REUSE',
      inspectedAt: json['inspectedAt'] != null
          ? DateTime.parse(json['inspectedAt'] as String)
          : DateTime.now(),
    );
  }

  static RecentInspectionStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return RecentInspectionStatus.approved;
      case 'rejected':
        return RecentInspectionStatus.rejected;
      case 'inreview':
      case 'in_review':
        return RecentInspectionStatus.inReview;
      default:
        return RecentInspectionStatus.inReview;
    }
  }

  String get formattedTime {
    final hour = inspectedAt.hour;
    final minute = inspectedAt.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
