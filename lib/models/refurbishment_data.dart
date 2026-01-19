/// Datos técnicos capturados durante el reacondicionamiento
class RefurbishmentData {
  final double? measuredPowerWatts;
  final double? measuredVoltage;
  final double? healthPercentage;
  final double? dimensionLength;
  final double? dimensionWidth;
  final double? dimensionHeight;
  final String? notes;

  RefurbishmentData({
    this.measuredPowerWatts,
    this.measuredVoltage,
    this.healthPercentage,
    this.dimensionLength,
    this.dimensionWidth,
    this.dimensionHeight,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      if (measuredPowerWatts != null) 'measuredPowerWatts': measuredPowerWatts,
      if (measuredVoltage != null) 'measuredVoltage': measuredVoltage,
      if (healthPercentage != null) 'healthPercentage': healthPercentage,
      if (dimensionLength != null) 'dimensionLength': dimensionLength,
      if (dimensionWidth != null) 'dimensionWidth': dimensionWidth,
      if (dimensionHeight != null) 'dimensionHeight': dimensionHeight,
      if (notes != null) 'notes': notes,
    };
  }
}
