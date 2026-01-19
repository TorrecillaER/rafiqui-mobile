enum PanelType {
  polycrystalline, // Poli-cristalino
  monocrystalline, // Mono-cristalino
}

extension PanelTypeExtension on PanelType {
  String get displayName {
    switch (this) {
      case PanelType.polycrystalline:
        return 'Poli-cristalino';
      case PanelType.monocrystalline:
        return 'Mono-cristalino';
    }
  }
}

enum PanelClass {
  classA,
  classB,
  classC,
}

extension PanelClassExtension on PanelClass {
  String get displayName {
    switch (this) {
      case PanelClass.classA:
        return 'Clase A';
      case PanelClass.classB:
        return 'Clase B';
      case PanelClass.classC:
        return 'Clase C';
    }
  }
}

class ScannedPanel {
  final String id;
  final String serialNumber;
  final PanelType type;
  final PanelClass panelClass;
  final DateTime scannedAt;
  final bool isLinked;
  final String? linkedLotId;

  ScannedPanel({
    required this.id,
    required this.serialNumber,
    required this.type,
    required this.panelClass,
    required this.scannedAt,
    this.isLinked = false,
    this.linkedLotId,
  });

  String get formattedTime {
    final hour = scannedAt.hour;
    final minute = scannedAt.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
