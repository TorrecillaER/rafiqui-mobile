import 'package:flutter/material.dart';

enum RouteStatus {
  pending,    // Pendiente
  inProgress, // En progreso
  completed,  // Completada
  scheduled,  // Programada
}

extension RouteStatusExtension on RouteStatus {
  String get displayName {
    switch (this) {
      case RouteStatus.pending:
        return 'PENDIENTE';
      case RouteStatus.inProgress:
        return 'EN RUTA';
      case RouteStatus.completed:
        return 'COMPLETADA';
      case RouteStatus.scheduled:
        return 'PROGRAMADA';
    }
  }

  Color get color {
    switch (this) {
      case RouteStatus.pending:
        return const Color(0xFFF59E0B); // Amber
      case RouteStatus.inProgress:
        return const Color(0xFF10B981); // Green
      case RouteStatus.completed:
        return const Color(0xFF6B7280); // Gray
      case RouteStatus.scheduled:
        return const Color(0xFF3B82F6); // Blue
    }
  }
}

class CollectionRoute {
  final String id;
  final String title;
  final String address;
  final String panelInfo;
  final String timeSlot;
  final RouteStatus status;
  final String? phoneNumber;

  CollectionRoute({
    required this.id,
    required this.title,
    required this.address,
    required this.panelInfo,
    required this.timeSlot,
    required this.status,
    this.phoneNumber,
  });
}
