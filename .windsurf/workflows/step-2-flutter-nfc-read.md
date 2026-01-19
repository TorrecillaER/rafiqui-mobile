---
description: Implementar lectura de ID de tags NFC en Flutter
---

# Implementar Lectura de Tags NFC

Este workflow implementa la funcionalidad para leer el ID único de un tag NFC, que será el identificador digital del panel solar.

## Contexto

En el flujo de Rafiqui:
1. El **Chofer** pega un tag NFC al panel solar
2. Escanea el tag con la app para vincularlo a una solicitud
3. El **ID del tag** se convierte en la identidad digital del panel

## Requisitos Previos

- Haber completado `/step-1-flutter-nfc-setup`
- Dispositivo físico con NFC disponible

## Pasos

### 1. Crear servicio NFC

Crear archivo `lib/services/nfc_service.dart`:

```dart
import 'dart:typed_data';
import 'package:nfc_manager/nfc_manager.dart';

class NfcService {
  /// Verifica si el dispositivo soporta NFC
  Future<bool> isNfcAvailable() async {
    return await NfcManager.instance.isAvailable();
  }

  /// Inicia sesión de lectura NFC
  /// Retorna el ID del tag como String hexadecimal
  Future<String?> startNfcSession({
    required Function(String tagId) onTagRead,
    required Function(String error) onError,
  }) async {
    try {
      final isAvailable = await isNfcAvailable();
      if (!isAvailable) {
        onError('NFC no disponible en este dispositivo');
        return null;
      }

      NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            final tagId = _extractTagId(tag);
            if (tagId != null) {
              onTagRead(tagId);
            } else {
              onError('No se pudo leer el ID del tag');
            }
            await NfcManager.instance.stopSession();
          } catch (e) {
            onError('Error al procesar tag: $e');
            await NfcManager.instance.stopSession(errorMessage: e.toString());
          }
        },
        onError: (error) async {
          onError('Error NFC: ${error.message}');
        },
      );

      return null;
    } catch (e) {
      onError('Error iniciando sesión NFC: $e');
      return null;
    }
  }

  /// Detiene la sesión NFC activa
  Future<void> stopNfcSession() async {
    await NfcManager.instance.stopSession();
  }

  /// Extrae el ID único del tag en formato hexadecimal
  String? _extractTagId(NfcTag tag) {
    // Intentar obtener ID de diferentes tipos de tags
    
    // NfcA (Android)
    final nfcA = NfcA.from(tag);
    if (nfcA != null) {
      return _bytesToHex(nfcA.identifier);
    }

    // NfcB (Android)
    final nfcB = NfcB.from(tag);
    if (nfcB != null) {
      return _bytesToHex(nfcB.identifier);
    }

    // NfcF (Android - FeliCa)
    final nfcF = NfcF.from(tag);
    if (nfcF != null) {
      return _bytesToHex(nfcF.identifier);
    }

    // NfcV (Android - ISO 15693)
    final nfcV = NfcV.from(tag);
    if (nfcV != null) {
      return _bytesToHex(nfcV.identifier);
    }

    // ISO7816 (iOS)
    final iso7816 = Iso7816.from(tag);
    if (iso7816 != null) {
      return _bytesToHex(iso7816.identifier);
    }

    // MiFare (iOS)
    final miFare = MiFare.from(tag);
    if (miFare != null) {
      return _bytesToHex(miFare.identifier);
    }

    // FeliCa (iOS)
    final feliCa = FeliCa.from(tag);
    if (feliCa != null) {
      return _bytesToHex(feliCa.currentIDm);
    }

    return null;
  }

  /// Convierte bytes a string hexadecimal
  String _bytesToHex(Uint8List bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(':').toUpperCase();
  }
}
```

### 2. Crear modelo para Tag NFC

Crear archivo `lib/models/nfc_tag_model.dart`:

```dart
class NfcTagModel {
  final String tagId;
  final DateTime scannedAt;
  final String? linkedPanelId;

  NfcTagModel({
    required this.tagId,
    required this.scannedAt,
    this.linkedPanelId,
  });

  Map<String, dynamic> toJson() => {
    'tagId': tagId,
    'scannedAt': scannedAt.toIso8601String(),
    'linkedPanelId': linkedPanelId,
  };

  factory NfcTagModel.fromJson(Map<String, dynamic> json) => NfcTagModel(
    tagId: json['tagId'] as String,
    scannedAt: DateTime.parse(json['scannedAt'] as String),
    linkedPanelId: json['linkedPanelId'] as String?,
  );

  @override
  String toString() => 'NfcTag(id: $tagId, scanned: $scannedAt)';
}
```

### 3. Crear pantalla de escaneo NFC

Crear archivo `lib/screens/nfc_scan_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../services/nfc_service.dart';
import '../models/nfc_tag_model.dart';

class NfcScanScreen extends StatefulWidget {
  const NfcScanScreen({super.key});

  @override
  State<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends State<NfcScanScreen> {
  final NfcService _nfcService = NfcService();
  
  bool _isScanning = false;
  bool _nfcAvailable = false;
  String? _lastTagId;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkNfcAvailability();
  }

  Future<void> _checkNfcAvailability() async {
    final available = await _nfcService.isNfcAvailable();
    setState(() {
      _nfcAvailable = available;
    });
  }

  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _errorMessage = null;
      _lastTagId = null;
    });

    await _nfcService.startNfcSession(
      onTagRead: (tagId) {
        setState(() {
          _lastTagId = tagId;
          _isScanning = false;
        });
        
        // Crear modelo del tag escaneado
        final tag = NfcTagModel(
          tagId: tagId,
          scannedAt: DateTime.now(),
        );
        
        _showSuccessDialog(tag);
      },
      onError: (error) {
        setState(() {
          _errorMessage = error;
          _isScanning = false;
        });
      },
    );
  }

  Future<void> _stopScan() async {
    await _nfcService.stopNfcSession();
    setState(() {
      _isScanning = false;
    });
  }

  void _showSuccessDialog(NfcTagModel tag) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Tag Detectado'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID del Tag:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            SelectableText(
              tag.tagId,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Escaneado: ${tag.scannedAt.toString().substring(0, 19)}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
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
              // TODO: Navegar a pantalla de vinculación con panel
            },
            child: const Text('Vincular Panel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear NFC'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono NFC animado
              Icon(
                Icons.nfc,
                size: 120,
                color: _isScanning ? Colors.green : Colors.grey[400],
              ),
              const SizedBox(height: 32),
              
              // Estado NFC
              if (!_nfcAvailable)
                const Card(
                  color: Colors.red,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'NFC no disponible',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // Mensaje de estado
              if (_nfcAvailable) ...[
                Text(
                  _isScanning
                      ? 'Acerca el dispositivo al tag NFC...'
                      : 'Presiona el botón para escanear',
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Botón de escaneo
                ElevatedButton.icon(
                  onPressed: _isScanning ? _stopScan : _startScan,
                  icon: Icon(_isScanning ? Icons.stop : Icons.nfc),
                  label: Text(_isScanning ? 'Detener' : 'Iniciar Escaneo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isScanning ? Colors.red : Colors.green[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                ),
              ],
              
              // Último tag leído
              if (_lastTagId != null) ...[
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Último Tag Leído:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          _lastTagId!,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              
              // Error
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nfcService.stopNfcSession();
    super.dispose();
  }
}
```

### 4. Integrar pantalla en la app

Editar `lib/main.dart` para incluir la navegación:

```dart
import 'package:flutter/material.dart';
import 'screens/nfc_scan_screen.dart';

void main() {
  runApp(const RafiquiOperatorsApp());
}

class RafiquiOperatorsApp extends StatelessWidget {
  const RafiquiOperatorsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rafiqui Operators',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rafiqui Operators'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.solar_power,
              size: 80,
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            const Text(
              'Sistema de Gestión\nde Paneles Solares',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NfcScanScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.nfc),
              label: const Text('Escanear Tag NFC'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

// turbo
### 5. Verificar compilación

```bash
flutter build apk --debug
```

## Pruebas

### En dispositivo físico Android:

1. Conectar dispositivo con USB debugging
2. Ejecutar: `flutter run`
3. Presionar "Iniciar Escaneo"
4. Acercar un tag NFC al dispositivo
5. Verificar que se muestra el ID del tag

### En dispositivo físico iOS:

1. Abrir proyecto en Xcode: `open ios/Runner.xcworkspace`
2. Configurar signing team
3. Ejecutar en dispositivo
4. Probar escaneo NFC

## Verificación Final

- [ ] `NfcService` creado en `lib/services/`
- [ ] `NfcTagModel` creado en `lib/models/`
- [ ] `NfcScanScreen` creado en `lib/screens/`
- [ ] `main.dart` actualizado con navegación
- [ ] App compila sin errores
- [ ] Lectura de tag NFC funciona en dispositivo físico

## Siguiente Paso

Continuar con la **Fase 2** del proyecto: conectar la lectura NFC con el backend para vincular tags a solicitudes de recolección.
