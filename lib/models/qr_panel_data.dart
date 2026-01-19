import 'dart:convert';

class QrPanelData {
  final String qrCode;
  final String brand;
  final String model;

  QrPanelData({
    required this.qrCode,
    required this.brand,
    required this.model,
  });

  factory QrPanelData.fromJson(Map<String, dynamic> json) {
    return QrPanelData(
      qrCode: json['qrCode'] as String? ?? '',
      brand: json['brand'] as String? ?? 'Desconocido',
      model: json['model'] as String? ?? 'Desconocido',
    );
  }

  /// Intenta parsear el contenido del QR
  /// Retorna null si el formato es inválido
  static QrPanelData? tryParse(String rawValue) {
    try {
      // Intentar parsear como JSON
      final json = jsonDecode(rawValue) as Map<String, dynamic>;
      
      // Validar que tenga al menos qrCode
      if (!json.containsKey('qrCode') || json['qrCode'] == null) {
        return null;
      }
      
      return QrPanelData.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  @override
  String toString() => 'QrPanelData(qrCode: $qrCode, brand: $brand, model: $model)';
}
