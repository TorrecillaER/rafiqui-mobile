---
description: Implementar escaneo QR funcional para Inspector con validación de panel
---

# Step 15: Escaneo QR para Inspector

Este workflow implementa la funcionalidad de escaneo QR en la pantalla del inspector, validando que el panel exista y tenga un estado válido para inspección.

## Prerrequisitos

- [ ] App Flutter funcionando
- [ ] Dependencia `mobile_scanner: ^5.1.1` en pubspec.yaml (ya instalada)
- [ ] Backend con endpoint de validación de panel
- [ ] Permisos de cámara configurados

---

## Paso 1: Verificar Permisos de Cámara

### Android (`android/app/src/main/AndroidManifest.xml`)

Verificar que exista:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" android:required="false" />
```

### iOS (`ios/Runner/Info.plist`)

Verificar que exista:

```xml
<key>NSCameraUsageDescription</key>
<string>Se necesita acceso a la cámara para escanear códigos QR de paneles solares</string>
```

---

## Paso 2: Agregar Estado `inspecting` al Modelo Asset

Modificar `lib/models/asset.dart`:

```dart
enum AssetStatus {
  collected,
  warehouseReceived,
  inspecting,      // ← AGREGAR: Estado intermedio durante inspección
  inspected,
  reused,
  recycled,
}
```

Actualizar el método `_parseStatus`:

```dart
static AssetStatus _parseStatus(String? status) {
  switch (status?.toUpperCase()) {
    case 'COLLECTED':
      return AssetStatus.collected;
    case 'WAREHOUSE_RECEIVED':
      return AssetStatus.warehouseReceived;
    case 'INSPECTING':           // ← AGREGAR
      return AssetStatus.inspecting;
    case 'INSPECTED':
      return AssetStatus.inspected;
    case 'REUSED':
      return AssetStatus.reused;
    case 'RECYCLED':
      return AssetStatus.recycled;
    default:
      return AssetStatus.collected;
  }
}
```

Actualizar `statusLabel`:

```dart
String get statusLabel {
  switch (status) {
    case AssetStatus.collected:
      return 'Recolectado';
    case AssetStatus.warehouseReceived:
      return 'En Almacén';
    case AssetStatus.inspecting:        // ← AGREGAR
      return 'En Inspección';
    case AssetStatus.inspected:
      return 'Inspeccionado';
    case AssetStatus.reused:
      return 'Reusado';
    case AssetStatus.recycled:
      return 'Reciclado';
  }
}
```

---

## Paso 3: Actualizar InspectionService para Validar y Cambiar Estado

Modificar `lib/services/inspection_service.dart`:

### 3.1 Agregar método para buscar por QR Code

```dart
/// Buscar asset por QR Code y validar para inspección
/// Si el estado es IN_TRANSIT o COLLECTED, lo cambia a INSPECTING
Future<ApiResponse<Asset?>> findAssetByQrCode(String qrCode) async {
  try {
    // Buscar el asset por qrCode
    final response = await client.get('/assets', queryParameters: {'qrCode': qrCode});
    final List<dynamic> data = response.data as List<dynamic>;
    
    if (data.isEmpty) {
      return ApiResponse.error(
        'Panel no encontrado en los registros. Verifica el código QR.',
        statusCode: 404,
      );
    }
    
    final asset = Asset.fromJson(data.first as Map<String, dynamic>);
    
    // Validar estado del panel
    if (asset.status == AssetStatus.inspected || 
        asset.status == AssetStatus.reused || 
        asset.status == AssetStatus.recycled) {
      return ApiResponse.error(
        'Este panel ya ha sido inspeccionado previamente.',
        statusCode: 409,
      );
    }
    
    // Estados válidos para inspección: collected, warehouseReceived, inspecting
    if (asset.status != AssetStatus.collected && 
        asset.status != AssetStatus.warehouseReceived &&
        asset.status != AssetStatus.inspecting) {
      return ApiResponse.error(
        'Este panel no está disponible para inspección. Estado: ${asset.statusLabel}',
        statusCode: 400,
      );
    }
    
    // Si está en collected o warehouseReceived, cambiar a inspecting
    if (asset.status == AssetStatus.collected || 
        asset.status == AssetStatus.warehouseReceived) {
      await _updateAssetStatus(asset.id, 'INSPECTING');
    }
    
    return ApiResponse.success(asset);
  } catch (e) {
    return ApiResponse.error('Error al buscar panel: ${e.toString()}');
  }
}

/// Actualizar estado del asset en el backend
Future<void> _updateAssetStatus(String assetId, String newStatus) async {
  await client.patch('/assets/$assetId', data: {'status': newStatus});
}
```

### 3.2 Actualizar método findAssetByNfcTag para usar la misma lógica

```dart
/// Buscar asset por NFC Tag ID y validar para inspección
Future<ApiResponse<Asset?>> findAssetByNfcTag(String nfcTagId) async {
  try {
    final response = await client.get('/assets', queryParameters: {'nfcTagId': nfcTagId});
    final List<dynamic> data = response.data as List<dynamic>;
    
    if (data.isEmpty) {
      return ApiResponse.error(
        'Panel no encontrado. Verifica que haya sido escaneado por un Recolector.',
        statusCode: 404,
      );
    }
    
    final asset = Asset.fromJson(data.first as Map<String, dynamic>);
    
    // Validar estado del panel
    if (asset.status == AssetStatus.inspected || 
        asset.status == AssetStatus.reused || 
        asset.status == AssetStatus.recycled) {
      return ApiResponse.error(
        'Este panel ya ha sido inspeccionado previamente.',
        statusCode: 409,
      );
    }
    
    // Estados válidos para inspección
    if (asset.status != AssetStatus.collected && 
        asset.status != AssetStatus.warehouseReceived &&
        asset.status != AssetStatus.inspecting) {
      return ApiResponse.error(
        'Este panel no está disponible para inspección. Estado: ${asset.statusLabel}',
        statusCode: 400,
      );
    }
    
    // Si está en collected o warehouseReceived, cambiar a inspecting
    if (asset.status == AssetStatus.collected || 
        asset.status == AssetStatus.warehouseReceived) {
      await _updateAssetStatus(asset.id, 'INSPECTING');
    }
    
    return ApiResponse.success(asset);
  } catch (e) {
    return ApiResponse.error('Error al buscar panel: ${e.toString()}');
  }
}
```

---

## Paso 4: Agregar Método en InspectorProvider

Modificar `lib/providers/inspector_provider.dart`:

```dart
/// Buscar asset por QR Code - consulta al backend para validar estado
Future<bool> findAssetByQrCode(String qrCode) async {
  _isLoading = true;
  _error = null;
  notifyListeners();

  final response = await _inspectionService.findAssetByQrCode(qrCode);
  
  _isLoading = false;

  if (response.success && response.data != null) {
    _currentAsset = response.data;
    notifyListeners();
    return true;
  } else {
    _error = response.error ?? 'Panel no encontrado';
    notifyListeners();
    return false;
  }
}
```

---

## Paso 5: Implementar Escaneo QR en InspectorScanScreen

Modificar `lib/screens/inspector/inspector_scan_screen.dart`:

### 5.1 Agregar imports

```dart
import 'package:mobile_scanner/mobile_scanner.dart';
```

### 5.2 Agregar controller para el scanner

En la clase `_InspectorScanScreenState`, agregar:

```dart
MobileScannerController? _scannerController;
bool _hasScanned = false; // Para evitar escaneos múltiples
```

### 5.3 Implementar método _startQrScan

Reemplazar el método `_startQrScan`:

```dart
void _startQrScan() {
  _hasScanned = false;
  
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _buildQrScannerSheet(),
  );
}

Widget _buildQrScannerSheet() {
  _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  return Container(
    height: MediaQuery.of(context).size.height * 0.8,
    decoration: const BoxDecoration(
      color: Colors.black,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    child: Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Escanear Código QR',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  _scannerController?.dispose();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
        // Scanner
        Expanded(
          child: Stack(
            children: [
              MobileScanner(
                controller: _scannerController,
                onDetect: _onQrDetected,
              ),
              // Overlay con marco de escaneo
              Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.primary, width: 3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              // Instrucciones
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Text(
                  'Alinea el código QR dentro del marco',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void _onQrDetected(BarcodeCapture capture) async {
  // Evitar múltiples escaneos
  if (_hasScanned) return;
  
  final List<Barcode> barcodes = capture.barcodes;
  if (barcodes.isEmpty) return;
  
  final String? qrCode = barcodes.first.rawValue;
  if (qrCode == null || qrCode.isEmpty) return;
  
  _hasScanned = true;
  
  // Cerrar el scanner
  _scannerController?.dispose();
  Navigator.pop(context);
  
  // Procesar el código QR
  await _processQrCode(qrCode);
}

Future<void> _processQrCode(String qrCode) async {
  setState(() => _isScanning = true);
  
  final provider = context.read<InspectorProvider>();
  final success = await provider.findAssetByQrCode(qrCode);
  
  if (!mounted) return;
  
  setState(() => _isScanning = false);
  
  if (success) {
    // Panel válido - navegar a pantalla de inspección
    Navigator.pushNamed(context, '/inspector/inspect');
  } else {
    // Mostrar error
    _showErrorDialog(
      provider.error ?? 'Error desconocido',
      qrCode,
    );
  }
}

void _showErrorDialog(String message, String scannedCode) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(
        Icons.error_outline,
        color: AppColors.error,
        size: 48,
      ),
      title: const Text('Panel No Disponible'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.qr_code, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  scannedCode,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            _startQrScan(); // Permitir escanear otro
          },
          child: const Text('Escanear Otro'),
        ),
      ],
    ),
  );
}
```

### 5.4 Limpiar controller en dispose

```dart
@override
void dispose() {
  _scannerController?.dispose();
  super.dispose();
}
```

---

## Paso 6: Actualizar Método de Entrada Manual

Actualizar `_showManualEntryDialog` para usar QR Code:

```dart
void _showManualEntryDialog() {
  final controller = TextEditingController();
  
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Ingresar Código Manualmente'),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: 'Ej: PANEL-001 o NFC-1234',
          labelText: 'Código del Panel',
        ),
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (controller.text.isEmpty) return;
            
            Navigator.pop(dialogContext);
            
            final code = controller.text.trim();
            
            // Determinar si es NFC o QR basado en el prefijo
            if (code.toUpperCase().startsWith('NFC')) {
              await _processNfcCode(code);
            } else {
              await _processQrCode(code);
            }
          },
          child: const Text('Buscar'),
        ),
      ],
    ),
  );
}

Future<void> _processNfcCode(String nfcCode) async {
  setState(() => _isScanning = true);
  
  final provider = context.read<InspectorProvider>();
  final success = await provider.findAssetByNfc(nfcCode);
  
  if (!mounted) return;
  
  setState(() => _isScanning = false);
  
  if (success) {
    Navigator.pushNamed(context, '/inspector/inspect');
  } else {
    _showErrorDialog(
      provider.error ?? 'Panel no encontrado',
      nfcCode,
    );
  }
}
```

---

## Verificación

### Probar escaneo QR

1. Ejecutar la app: `flutter run`
2. Ir a la pantalla de Inspector > Escanear
3. Presionar botón "ESCANEAR QR"
4. Escanear un código QR de un panel

### Casos de prueba

| Código QR | Estado en BD | Resultado Esperado |
|-----------|--------------|-------------------|
| PANEL-001 | collected | ✅ Navega a inspección, estado → inspecting |
| PANEL-002 | warehouseReceived | ✅ Navega a inspección, estado → inspecting |
| PANEL-003 | inspecting | ✅ Navega a inspección (continúa) |
| PANEL-004 | inspected | ❌ Error: "Ya fue inspeccionado" |
| PANEL-999 | No existe | ❌ Error: "No encontrado en registros" |

---

## Troubleshooting

### Error: "Camera permission denied"
- Verificar permisos en AndroidManifest.xml e Info.plist
- En iOS, ir a Settings > App > Camera

### Error: "MobileScannerException"
- Asegurar que el dispositivo tiene cámara
- Probar en dispositivo físico (emulador puede fallar)

### El scanner no detecta códigos
- Verificar iluminación
- Asegurar que el código QR está dentro del marco
- Probar con `detectionSpeed: DetectionSpeed.noDuplicates`
