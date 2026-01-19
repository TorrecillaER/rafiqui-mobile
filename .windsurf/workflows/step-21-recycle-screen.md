---
description: Crear pantalla de reciclaje con botón de confirmación y popup
---

# Step 21: Pantalla de Reciclaje en App Mobile

Este workflow crea la pantalla de reciclaje para el operador, con un botón grande de confirmación y popup de advertencia antes de procesar el reciclaje.

## Prerequisitos

- Backend con endpoint `/recycle/process` funcionando
- Panel con estado `RECYCLE` o inspección con resultado `RECYCLE`
- Estilos de `app_theme.dart` disponibles

---

## Paso 1: Agregar Servicio de Reciclaje

Crear `lib/services/recycle_service.dart`:

```dart
import 'dart:convert';
import '../models/asset.dart';
import 'api_client.dart';
import 'base_service.dart';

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
      asset: json['asset'] != null ? Asset.fromJson(json['asset']) : null,
      canRecycle: json['canRecycle'] ?? false,
      reason: json['reason'] ?? '',
    );
  }
}

class RecycleMaterials {
  final double aluminum;
  final double glass;
  final double silicon;
  final double copper;

  RecycleMaterials({
    required this.aluminum,
    required this.glass,
    required this.silicon,
    required this.copper,
  });

  factory RecycleMaterials.fromJson(Map<String, dynamic> json) {
    return RecycleMaterials(
      aluminum: (json['aluminum'] ?? 0).toDouble(),
      glass: (json['glass'] ?? 0).toDouble(),
      silicon: (json['silicon'] ?? 0).toDouble(),
      copper: (json['copper'] ?? 0).toDouble(),
    );
  }

  double get total => aluminum + glass + silicon + copper;
}

class RecycleResult {
  final bool success;
  final String message;
  final String? recordId;
  final double panelWeightKg;
  final RecycleMaterials materials;
  final String? blockchainTxHash;

  RecycleResult({
    required this.success,
    required this.message,
    this.recordId,
    required this.panelWeightKg,
    required this.materials,
    this.blockchainTxHash,
  });

  factory RecycleResult.fromJson(Map<String, dynamic> json) {
    final record = json['recycleRecord'] as Map<String, dynamic>? ?? {};
    final materialsJson = record['materials'] as Map<String, dynamic>? ?? {};
    
    return RecycleResult(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      recordId: record['id'],
      panelWeightKg: (record['panelWeightKg'] ?? 20).toDouble(),
      materials: RecycleMaterials.fromJson(materialsJson),
      blockchainTxHash: record['blockchainTxHash'],
    );
  }
}

class RecycleService extends BaseService {
  final ApiClient client = ApiClient();

  /// Verificar si un panel puede ser reciclado
  Future<ApiResponse<RecycleCheckResult>> checkRecycle(String qrCode) async {
    try {
      final response = await client.get('/recycle/check/$qrCode');
      final data = response.data as Map<String, dynamic>;
      return ApiResponse.success(RecycleCheckResult.fromJson(data));
    } catch (e) {
      return ApiResponse.error('Error al verificar panel: ${e.toString()}');
    }
  }

  /// Procesar reciclaje de un panel
  Future<ApiResponse<RecycleResult>> processRecycle({
    required String assetId,
    required String operatorId,
    double panelWeightKg = 20.0,
  }) async {
    try {
      final response = await client.post('/recycle/process', data: {
        'assetId': assetId,
        'operatorId': operatorId,
        'panelWeightKg': panelWeightKg,
      });
      
      final data = response.data as Map<String, dynamic>;
      return ApiResponse.success(RecycleResult.fromJson(data));
    } catch (e) {
      return ApiResponse.error('Error al procesar reciclaje: ${e.toString()}');
    }
  }

  /// Obtener stock de materiales
  Future<ApiResponse<List<Map<String, dynamic>>>> getMaterialStock() async {
    try {
      final response = await client.get('/recycle/materials');
      final data = response.data as List<dynamic>;
      return ApiResponse.success(
        data.map((e) => e as Map<String, dynamic>).toList(),
      );
    } catch (e) {
      return ApiResponse.error('Error al obtener materiales: ${e.toString()}');
    }
  }
}
```

---

## Paso 2: Crear Pantalla de Reciclaje

Crear `lib/screens/inspector/recycle_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/asset.dart';
import '../../services/recycle_service.dart';
import '../../utils/app_theme.dart';

class RecycleScreen extends StatefulWidget {
  final String assetId;
  final String assetQrCode;
  final String? brand;
  final String? model;

  const RecycleScreen({
    super.key,
    required this.assetId,
    required this.assetQrCode,
    this.brand,
    this.model,
  });

  @override
  State<RecycleScreen> createState() => _RecycleScreenState();
}

class _RecycleScreenState extends State<RecycleScreen>
    with SingleTickerProviderStateMixin {
  final RecycleService _recycleService = RecycleService();
  
  bool _isProcessing = false;
  bool _isCompleted = false;
  RecycleResult? _result;
  String? _error;
  
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _showConfirmationDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildConfirmationDialog(),
    );

    if (confirmed == true) {
      await _processRecycle();
    }
  }

  Widget _buildConfirmationDialog() {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AppGradients.darkGradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.orange.withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Warning Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            
            // Title
            const Text(
              '⚠️ Confirmar Reciclaje',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            // Warning Message
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    '¿Estás seguro de que quieres marcar este panel como reciclado?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '⚡ Una vez realizada la separación de materiales, esta acción NO tiene vuelta atrás.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Panel Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.solar_power, color: AppColors.secondary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.brand ?? 'Panel Solar',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'QR: ${widget.assetQrCode}',
                          style: TextStyle(
                            color: AppColors.textLight.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Materials Preview
            const Text(
              'Se separarán los siguientes materiales:',
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMaterialChip('🔩', 'Aluminio', '7.0 kg'),
                _buildMaterialChip('🪟', 'Vidrio', '8.0 kg'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMaterialChip('💎', 'Silicio', '3.0 kg'),
                _buildMaterialChip('🔶', 'Cobre', '2.0 kg'),
              ],
            ),
            const SizedBox(height: 24),
            
            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.white.withOpacity(0.3)),
                      ),
                    ),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Sí, Reciclar',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialChip(String emoji, String name, String amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                amount,
                style: TextStyle(
                  color: AppColors.textLight.withOpacity(0.7),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _processRecycle() async {
    setState(() {
      _isProcessing = true;
      _error = null;
    });

    // TODO: Obtener operatorId real del usuario logueado
    const operatorId = 'operator-demo-id';

    final response = await _recycleService.processRecycle(
      assetId: widget.assetId,
      operatorId: operatorId,
    );

    if (!mounted) return;

    if (response.success && response.data != null) {
      HapticFeedback.heavyImpact();
      setState(() {
        _isProcessing = false;
        _isCompleted = true;
        _result = response.data;
      });
    } else {
      setState(() {
        _isProcessing = false;
        _error = response.error ?? 'Error desconocido';
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ ${response.error}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.darkGradient,
        ),
        child: SafeArea(
          child: _isCompleted ? _buildSuccessView() : _buildMainView(),
        ),
      ),
    );
  }

  Widget _buildMainView() {
    return Column(
      children: [
        // App Bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const Expanded(
                child: Text(
                  'Reciclaje de Panel',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Panel Info Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.solar_power,
                        size: 48,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.brand ?? 'Panel Solar',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (widget.model != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.model!,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textLight.withOpacity(0.7),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '♻️ APROBADO PARA RECICLAJE',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Instructions
                Text(
                  'Presiona el botón para iniciar\nel proceso de reciclaje',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textLight.withOpacity(0.8),
                  ),
                ),

                const SizedBox(height: 40),

                // Big Recycle Button
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _isProcessing ? 1.0 : _pulseAnimation.value,
                      child: child,
                    );
                  },
                  child: GestureDetector(
                    onTap: _isProcessing ? null : _showConfirmationDialog,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _isProcessing
                              ? [Colors.grey, Colors.grey.shade700]
                              : [Colors.orange, Colors.deepOrange],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.4),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Center(
                        child: _isProcessing
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 4,
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.recycling,
                                    size: 64,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'RECICLAR',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Warning Text
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Colors.orange,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Los materiales serán separados y registrados en el inventario para su venta.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textLight.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Success Icon
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              size: 80,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            '¡Reciclaje Completado!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Los materiales han sido separados y registrados',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textLight.withOpacity(0.8),
            ),
          ),

          const SizedBox(height: 32),

          // Materials Summary
          if (_result != null) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    'Materiales Recuperados',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildMaterialRow('🔩 Aluminio', _result!.materials.aluminum),
                  _buildMaterialRow('🪟 Vidrio Solar', _result!.materials.glass),
                  _buildMaterialRow('💎 Silicio', _result!.materials.silicon),
                  _buildMaterialRow('🔶 Cobre', _result!.materials.copper),
                  const Divider(color: Colors.white24, height: 24),
                  _buildMaterialRow('📦 Total', _result!.materials.total, isTotal: true),
                ],
              ),
            ),

            if (_result!.blockchainTxHash != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link, color: AppColors.secondary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Registrado en Blockchain',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ],

          const Spacer(),

          // Done Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Volver al Inicio',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialRow(String name, double kg, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: Colors.white,
            ),
          ),
          Text(
            '${kg.toStringAsFixed(1)} kg',
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: FontWeight.bold,
              color: isTotal ? AppColors.success : AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## Paso 3: Actualizar InspectorScanScreen para Detectar RECYCLE

Modificar `lib/screens/inspector/inspector_scan_screen.dart` en el método `_handleQrCode`:

```dart
Future<void> _handleQrCode(String qrCodeRaw) async {
  setState(() => _isScanning = true);
  
  String qrCodeValue;
  
  try {
    final jsonData = json.decode(qrCodeRaw);
    if (jsonData is Map<String, dynamic> && jsonData.containsKey('qrCode')) {
      qrCodeValue = jsonData['qrCode'] as String;
    } else {
      qrCodeValue = qrCodeRaw;
    }
  } catch (e) {
    qrCodeValue = qrCodeRaw;
  }
  
  // 1. Primero verificar si es candidato para RECICLAJE
  final recycleService = RecycleService();
  final recycleCheck = await recycleService.checkRecycle(qrCodeValue);
  
  if (!mounted) return;
  
  if (recycleCheck.success && recycleCheck.data != null) {
    final checkResult = recycleCheck.data!;
    
    if (checkResult.canRecycle && checkResult.asset != null) {
      // Panel listo para reciclaje
      setState(() => _isScanning = false);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => RecycleScreen(
            assetId: checkResult.asset!.id,
            assetQrCode: checkResult.asset!.qrCode ?? checkResult.asset!.id,
            brand: checkResult.asset!.brand,
            model: checkResult.asset!.model,
          ),
        ),
      );
      return;
    }
  }
  
  // 2. Verificar si es candidato para ARTE
  final artService = ArtService();
  final artCheck = await artService.findArtCandidate(qrCodeValue);
  
  if (!mounted) return;
  
  if (artCheck.success && artCheck.data != null) {
    // Panel listo para arte
    setState(() => _isScanning = false);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ArtPublishFormScreen(
          assetId: artCheck.data!.id,
          assetQrCode: artCheck.data!.qrCode ?? artCheck.data!.id,
        ),
      ),
    );
    return;
  }
  
  // 3. Verificar si está listo para reacondicionamiento
  final inspectionService = InspectionService();
  final refurbishmentResponse = await inspectionService.findAssetForRefurbishment(qrCodeValue);
  
  if (!mounted) return;
  
  if (refurbishmentResponse.success && refurbishmentResponse.data != null) {
    setState(() => _isScanning = false);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RefurbishmentChecklistScreen(
          assetId: refurbishmentResponse.data!.id,
          assetQrCode: refurbishmentResponse.data!.qrCode ?? refurbishmentResponse.data!.id,
        ),
      ),
    );
    return;
  }
  
  // 4. Si no está listo para ninguno, intentar inspección normal
  final provider = context.read<InspectorProvider>();
  final success = await provider.findAssetByQrCode(qrCodeValue);
  
  if (!mounted) return;

  setState(() => _isScanning = false);

  if (success) {
    Navigator.pushNamed(context, '/inspector/inspect');
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.error ?? 'Panel no encontrado o no disponible'),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
```

---

## Paso 4: Agregar Imports Necesarios

En `inspector_scan_screen.dart`, agregar al inicio:

```dart
import '../../services/recycle_service.dart';
import '../../services/art_service.dart';
import 'recycle_screen.dart';
import 'art_publish_form_screen.dart';
```

---

## Verificación

### Flujo de prueba

1. Crear un panel con inspección resultado `RECYCLE`
2. Escanear el QR del panel en la app
3. Verificar que se redirige a `RecycleScreen`
4. Presionar el botón grande de reciclaje
5. Verificar que aparece el popup de confirmación
6. Confirmar el reciclaje
7. Verificar que aparece la pantalla de éxito con materiales
8. Verificar en BD que:
   - Asset tiene status `RECYCLED`
   - Existe `RecycleRecord` con los materiales
   - `MaterialStock` tiene los kg actualizados

### Verificar en backend

```bash
# Ver stock de materiales
curl http://localhost:4000/recycle/materials

# Ver historial de reciclajes
curl http://localhost:4000/recycle/history
```

---

## Resumen de Archivos

| Archivo | Descripción |
|---------|-------------|
| `lib/services/recycle_service.dart` | Servicio para comunicación con API de reciclaje |
| `lib/screens/inspector/recycle_screen.dart` | Pantalla principal de reciclaje |
| `lib/screens/inspector/inspector_scan_screen.dart` | Actualizado para detectar paneles RECYCLE |

---

## Diagrama de Flujo UI

```
┌─────────────────────────────────────┐
│         Inspector Scan Screen       │
│                                     │
│         [Escanear QR/NFC]           │
└────────────────┬────────────────────┘
                 │
                 ▼
        ┌────────────────┐
        │ ¿Estado RECYCLE?│
        └───────┬────────┘
                │ Sí
                ▼
┌─────────────────────────────────────┐
│          Recycle Screen             │
│                                     │
│    ┌─────────────────────────┐      │
│    │    Panel Solar Info     │      │
│    │    Brand / Model        │      │
│    │    ♻️ APROBADO RECICLAR │      │
│    └─────────────────────────┘      │
│                                     │
│         ┌───────────────┐           │
│         │               │           │
│         │   🔄 RECICLAR │  ← Botón  │
│         │               │    grande │
│         └───────────────┘           │
│                                     │
│    ⚠️ Los materiales serán         │
│    separados y registrados          │
└────────────────┬────────────────────┘
                 │ Tap
                 ▼
┌─────────────────────────────────────┐
│      Confirmation Dialog            │
│                                     │
│  ⚠️ Confirmar Reciclaje            │
│                                     │
│  ¿Estás seguro?                     │
│  Esta acción NO tiene vuelta atrás  │
│                                     │
│  Materiales a separar:              │
│  🔩 Aluminio 7kg  🪟 Vidrio 8kg    │
│  💎 Silicio 3kg   🔶 Cobre 2kg     │
│                                     │
│  [Cancelar]  [Sí, Reciclar]         │
└────────────────┬────────────────────┘
                 │ Confirmar
                 ▼
┌─────────────────────────────────────┐
│          Success Screen             │
│                                     │
│         ✅ ¡Completado!             │
│                                     │
│    Materiales Recuperados:          │
│    🔩 Aluminio    7.0 kg            │
│    🪟 Vidrio      8.0 kg            │
│    💎 Silicio     3.0 kg            │
│    🔶 Cobre       2.0 kg            │
│    ─────────────────────            │
│    📦 Total      20.0 kg            │
│                                     │
│    🔗 Registrado en Blockchain ✓    │
│                                     │
│       [Volver al Inicio]            │
└─────────────────────────────────────┘
```
