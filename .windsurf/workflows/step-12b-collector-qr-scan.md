---
description: Implementar escaneo QR para Recolector
---

# Escaneo QR para Recolector

Este workflow implementa el escaneo de códigos QR para registrar paneles solares durante la recolección.

## Contexto

- **Prerequisito**: Ejecutar `/step-12-connect-collector` primero
- **Librería QR**: `mobile_scanner` (más moderna que qr_code_scanner)
- **Formato QR**: JSON con campos `qrCode`, `brand`, `model`

## Formato del QR Code

Los códigos QR deben contener un JSON con la siguiente estructura:

```json
{"qrCode":"PANEL-001","brand":"SunPower","model":"SPR-X22-360"}
```

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `qrCode` | String | Identificador único del panel |
| `brand` | String | Marca del panel |
| `model` | String | Modelo del panel |

**Nota**: `nfcTagId` será `null` para paneles escaneados por QR.

## Pasos

### 1. Agregar dependencia de escáner QR

En `pubspec.yaml`:

```yaml
dependencies:
  mobile_scanner: ^5.1.1
```

// turbo
### 2. Ejecutar pub get

```bash
flutter pub get
```

### 3. Configurar permisos de cámara

**Android** - En `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Agregar permiso de cámara -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
    
    <application ...>
```

**iOS** - En `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Rafiqui necesita acceso a la cámara para escanear códigos QR de paneles solares</string>
```

### 4. Crear modelo para datos del QR

Crear `lib/models/qr_panel_data.dart`:

```dart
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
```

Agregar import en el archivo:

```dart
import 'dart:convert';
```

### 5. Actualizar AssetService para soportar QR

Modificar `lib/services/asset_service.dart`, agregar método:

```dart
  // Registrar panel escaneado con QR
  // nfcTagId será null, usamos qrCode como identificador
  Future<ApiResponse<Asset>> registerQrPanel({
    required String qrCode,
    required String brand,
    required String model,
    String? collectionRequestId,
  }) async {
    // Primero verificar si ya existe por qrCode
    // Usamos el campo nfcTagId para buscar también por qrCode
    // o podemos agregar un campo qrCode al modelo
    try {
      final existing = await client.get('/assets', queryParameters: {
        'qrCode': qrCode
      });
      final List<dynamic> data = existing.data as List<dynamic>;
      if (data.isNotEmpty) {
        return ApiResponse.error('Este panel ya fue registrado', statusCode: 409);
      }
    } catch (e) {
      // Continuar si no existe
    }

    // Crear nuevo asset con qrCode
    return safeCall(
      () => client.post('/assets', data: {
        'qrCode': qrCode,
        'brand': brand,
        'model': model,
        'nfcTagId': null,
        'status': 'COLLECTED',
        if (collectionRequestId != null) 'collectionRequestId': collectionRequestId,
      }),
      (json) => Asset.fromJson(json as Map<String, dynamic>),
    );
  }
```

### 6. Actualizar CollectorProvider para escaneo QR

Modificar `lib/providers/collector_provider.dart`, agregar método:

```dart
  // Escanear panel con QR
  Future<bool> scanPanelQr(QrPanelData qrData) async {
    if (_activeRequest == null) {
      _error = 'No hay recolección activa';
      notifyListeners();
      return false;
    }

    final response = await _assetService.registerQrPanel(
      qrCode: qrData.qrCode,
      brand: qrData.brand,
      model: qrData.model,
      collectionRequestId: _activeRequest!.id,
    );

    if (response.success && response.data != null) {
      _scannedAssets.add(response.data!);
      notifyListeners();
      return true;
    } else {
      _error = response.error;
      notifyListeners();
      return false;
    }
  }
```

Agregar import:

```dart
import '../models/qr_panel_data.dart';
```

### 7. Crear pantalla de escaneo QR

Crear `lib/screens/collector/qr_scan_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../models/qr_panel_data.dart';
import '../../providers/collector_provider.dart';
import '../../theme/app_colors.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  
  bool _isProcessing = false;
  String? _lastScannedCode;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectorProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear Panel'),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, state, child) {
                return Icon(
                  state.torchState == TorchState.on 
                      ? Icons.flash_on 
                      : Icons.flash_off,
                );
              },
            ),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Info de recolección activa
          _buildActiveRequestInfo(provider),
          
          // Contador de paneles escaneados
          _buildScannedCounter(provider),
          
          // Escáner QR
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                ),
                _buildScanOverlay(),
                if (_isProcessing) _buildProcessingOverlay(),
              ],
            ),
          ),
          
          // Botón para finalizar
          _buildBottomActions(provider),
        ],
      ),
    );
  }

  Widget _buildActiveRequestInfo(CollectorProvider provider) {
    final request = provider.activeRequest;
    if (request == null) return const SizedBox.shrink();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: AppColors.primary.withOpacity(0.1),
      child: Row(
        children: [
          const Icon(Icons.location_on, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              request.fullAddress,
              style: const TextStyle(fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannedCounter(CollectorProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.solar_power, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            '${provider.scannedAssets.length} paneles escaneados',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildScanOverlay() {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary, width: 3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.qr_code_scanner, size: 48, color: Colors.white54),
            SizedBox(height: 8),
            Text(
              'Apunta al código QR',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Registrando panel...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions(CollectorProvider provider) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: provider.scannedAssets.isEmpty 
                    ? null 
                    : () => _completeCollection(provider),
                icon: const Icon(Icons.check),
                label: const Text('Finalizar'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    
    final String? rawValue = barcodes.first.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;
    
    // Evitar escanear el mismo código repetidamente
    if (rawValue == _lastScannedCode) return;
    _lastScannedCode = rawValue;
    
    // Parsear datos del QR
    final qrData = QrPanelData.tryParse(rawValue);
    if (qrData == null) {
      _showError('Código QR inválido. Formato esperado: JSON con qrCode, brand, model');
      return;
    }
    
    setState(() => _isProcessing = true);
    
    final provider = context.read<CollectorProvider>();
    final success = await provider.scanPanelQr(qrData);
    
    setState(() => _isProcessing = false);
    
    if (success) {
      _showSuccess('Panel ${qrData.qrCode} registrado');
      // Resetear para permitir escanear otro código
      _lastScannedCode = null;
    } else {
      _showError(provider.error ?? 'Error al registrar panel');
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _completeCollection(CollectorProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Finalizar Recolección'),
        content: Text(
          '¿Confirmas que has recolectado ${provider.scannedAssets.length} paneles?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await provider.completeCollection();
    
    if (success && mounted) {
      Navigator.popUntil(context, (route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Recolección completada exitosamente!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
```

### 8. Agregar ruta en main.dart

En `lib/main.dart`, agregar la ruta:

```dart
import 'screens/collector/qr_scan_screen.dart';

// En MaterialApp routes:
// '/collector/scan': (context) => const QrScanScreen(),
```

### 9. Actualizar navegación desde Home del Recolector

En `lib/screens/collector/collector_home_screen.dart`, asegurarse que el botón "Iniciar Recolección" navegue a `/collector/scan`:

```dart
Future<void> _startCollection(CollectionRequest request) async {
  final provider = context.read<CollectorProvider>();
  final success = await provider.startCollection(request.id);
  
  if (success && mounted) {
    Navigator.pushNamed(context, '/collector/scan');
  }
}
```

// turbo
### 10. Verificar

```bash
flutter pub get
flutter analyze
flutter run
```

## Estructura de Archivos

```
lib/
├── models/
│   └── qr_panel_data.dart       # Nuevo
├── services/
│   └── asset_service.dart       # Actualizado con registerQrPanel
├── providers/
│   └── collector_provider.dart  # Actualizado con scanPanelQr
└── screens/
    └── collector/
        └── qr_scan_screen.dart  # Nuevo
```

## Verificación Final

- [ ] Dependencia `mobile_scanner` agregada
- [ ] Permisos de cámara configurados (Android e iOS)
- [ ] Modelo `QrPanelData` creado
- [ ] `AssetService.registerQrPanel()` implementado
- [ ] `CollectorProvider.scanPanelQr()` implementado
- [ ] Pantalla de escaneo QR creada
- [ ] Ruta `/collector/scan` configurada
- [ ] Escaneo detecta QR y parsea JSON
- [ ] Panel se registra en backend con `nfcTagId: null`
- [ ] Contador de paneles se actualiza
- [ ] Finalizar recolección funciona

## Flujo Completo

```
1. Recolector toma solicitud → status: ASSIGNED
2. Inicia recolección → status: IN_PROGRESS
3. Abre pantalla de escaneo QR
4. Escanea código QR del panel
5. App parsea JSON: {qrCode, brand, model}
6. POST /assets con datos del QR (nfcTagId: null)
7. Contador se actualiza
8. Repite para cada panel
9. Finaliza recolección → status: COMPLETED
```

## Formato QR para Generar

Usa https://es.qr-code-generator.com/ con "Texto libre":

```json
{"qrCode":"PANEL-001","brand":"SunPower","model":"SPR-X22-360"}
```

Ejemplos adicionales:
- `{"qrCode":"PANEL-002","brand":"LG","model":"NeON R 380W"}`
- `{"qrCode":"PANEL-003","brand":"Panasonic","model":"HIT N340"}`
- `{"qrCode":"PANEL-004","brand":"Canadian Solar","model":"CS6U-330P"}`
- `{"qrCode":"PANEL-005","brand":"JinkoSolar","model":"Tiger Pro 545W"}`
