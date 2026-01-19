---
description: Crear pantalla de escaneo QR/NFC con feedback para Recolector
---

# Crear Pantalla de Escaneo QR/NFC

Este workflow implementa la pantalla de escaneo con opciones de NFC y QR, actividad reciente y feedback de escaneo exitoso.

## Contexto

La pantalla de escaneo incluye:
- Header con info del recolector (nombre, rol)
- Card de lote activo con contador de paneles escaneados
- Banner de feedback de escaneo exitoso
- Lista de actividad reciente
- Botones de escaneo: NFC y QR
- Pantalla de feedback post-escaneo

**Nota**: El escaneo NFC estará mockeado ya que no hay permisos iOS configurados.

## Pasos

### 1. Crear modelo de panel escaneado

Crear archivo `lib/models/scanned_panel.dart`:

```dart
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
```

### 2. Crear pantalla de escaneo

Crear archivo `lib/screens/collector/collector_scan_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/scanned_panel.dart';

class CollectorScanScreen extends StatefulWidget {
  const CollectorScanScreen({super.key});

  @override
  State<CollectorScanScreen> createState() => _CollectorScanScreenState();
}

class _CollectorScanScreenState extends State<CollectorScanScreen> {
  // Mock data
  final String _userName = 'Juan P.';
  final String _activeLotId = 'REQ-2025';
  final String _lotStatus = 'En Proceso';
  int _scannedCount = 24;

  ScannedPanel? _lastScannedPanel;
  bool _showSuccessBanner = false;

  final List<ScannedPanel> _recentActivity = [
    ScannedPanel(
      id: '1',
      serialNumber: 'SN-9821',
      type: PanelType.polycrystalline,
      panelClass: PanelClass.classA,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 5)),
      isLinked: true,
      linkedLotId: 'REQ-2025',
    ),
    ScannedPanel(
      id: '2',
      serialNumber: 'SN-9820',
      type: PanelType.monocrystalline,
      panelClass: PanelClass.classA,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 8)),
      isLinked: true,
    ),
    ScannedPanel(
      id: '3',
      serialNumber: 'SN-9819',
      type: PanelType.polycrystalline,
      panelClass: PanelClass.classB,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 10)),
      isLinked: true,
    ),
    ScannedPanel(
      id: '4',
      serialNumber: 'SN-9818',
      type: PanelType.monocrystalline,
      panelClass: PanelClass.classA,
      scannedAt: DateTime.now().subtract(const Duration(minutes: 12)),
      isLinked: true,
    ),
  ];

  void _simulateNfcScan() {
    // Mock NFC scan - simulate successful scan
    final newPanel = ScannedPanel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      serialNumber: 'SN-${9822 + _scannedCount - 24}',
      type: PanelType.polycrystalline,
      panelClass: PanelClass.classA,
      scannedAt: DateTime.now(),
      isLinked: true,
      linkedLotId: _activeLotId,
    );

    setState(() {
      _lastScannedPanel = newPanel;
      _scannedCount++;
      _showSuccessBanner = true;
      _recentActivity.insert(0, newPanel);
    });

    // Show success feedback screen
    _showScanSuccessScreen(newPanel);
  }

  void _startQrScan() {
    // TODO: Implement QR scanning
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Escáner QR - Por implementar'),
      ),
    );
  }

  void _showScanSuccessScreen(ScannedPanel panel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScanSuccessScreen(
          panel: panel,
          lotId: _activeLotId,
          onScanAnother: () {
            Navigator.pop(context);
          },
          onCloseLot: () {
            Navigator.pop(context);
            // TODO: Implement close lot
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cerrar lote - Por implementar')),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildActiveLotCard(),
                    if (_showSuccessBanner && _lastScannedPanel != null)
                      _buildSuccessBanner(),
                    const SizedBox(height: 24),
                    _buildRecentActivity(),
                    const SizedBox(height: 100), // Space for bottom buttons
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildScanButtons(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () {
              // Navigate back or to routes
            },
            icon: const Icon(Icons.arrow_back),
            color: AppColors.textPrimary,
          ),
          // Logo
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.recycling,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Rafiki',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          // User info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'RECOLECTOR',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              Text(
                _userName,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.oxfordBlue,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveLotCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LOTE ACTIVO',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '#$_activeLotId',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.oxfordBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _lotStatus,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Scanned count card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paneles Escaneados',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_scannedCount',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.qr_code_2,
                    size: 40,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '¡Escaneo Exitoso!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                    children: [
                      const TextSpan(text: 'Panel '),
                      TextSpan(
                        text: '#${_lastScannedPanel?.serialNumber}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const TextSpan(text: ' vinculado al Lote '),
                      TextSpan(
                        text: '#$_activeLotId',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _showSuccessBanner = false;
              });
            },
            icon: Icon(Icons.close, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Actividad Reciente',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  // TODO: View all activity
                },
                child: const Text(
                  'Ver Todo',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._recentActivity.take(4).map((panel) => _buildActivityItem(panel)),
        ],
      ),
    );
  }

  Widget _buildActivityItem(ScannedPanel panel) {
    final isLatest = _recentActivity.first == panel;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLatest ? AppColors.secondary : Colors.grey.shade200,
          width: isLatest ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.solar_power,
              color: Colors.grey.shade600,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  panel.serialNumber,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${panel.formattedTime} • ${panel.type.displayName}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          // Status
          if (isLatest)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'VINCULADO',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            )
          else
            Icon(
              Icons.check_circle,
              color: AppColors.secondary,
              size: 24,
            ),
        ],
      ),
    );
  }

  Widget _buildScanButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // NFC Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _simulateNfcScan,
                    icon: const Icon(Icons.nfc, size: 24),
                    label: const Text('ESCANEAR NFC'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // QR Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _startQrScan,
                    icon: const Icon(Icons.qr_code_scanner, size: 24),
                    label: const Text('ESCANEAR QR'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.oxfordBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Seleccione el método de registro del panel',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Scan Success Screen
class ScanSuccessScreen extends StatelessWidget {
  final ScannedPanel panel;
  final String lotId;
  final VoidCallback onScanAnother;
  final VoidCallback onCloseLot;

  const ScanSuccessScreen({
    super.key,
    required this.panel,
    required this.lotId,
    required this.onScanAnother,
    required this.onCloseLot,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    // Success illustration
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.secondary.withOpacity(0.1),
                      ),
                      child: Center(
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.secondary,
                              width: 4,
                            ),
                          ),
                          child: const Icon(
                            Icons.check,
                            size: 60,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Success text
                    const Text(
                      '¡Escaneo Exitoso!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Panel info
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textPrimary,
                        ),
                        children: [
                          const TextSpan(text: 'Panel  '),
                          WidgetSpan(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '#${panel.serialNumber}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textPrimary,
                        ),
                        children: [
                          const TextSpan(text: 'vinculado al Lote '),
                          TextSpan(
                            text: '#$lotId',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Panel details card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'DETALLE DEL PANEL',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.tune,
                                  color: AppColors.secondary,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            panel.serialNumber,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDetailItem(
                                  'TIPO',
                                  panel.type.displayName,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildDetailItem(
                                  'ESTADO',
                                  panel.panelClass.displayName,
                                  showDot: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom buttons
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onScanAnother,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('ESCANEAR OTRO PANEL'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onCloseLot,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('CERRAR LOTE'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: BorderSide(color: Colors.grey.shade300),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            color: AppColors.textPrimary,
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.recycling,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Rafiki',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              Text(
                'RECOLECTOR',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              Text(
                'Juan P.',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.oxfordBlue,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, {bool showDot = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (showDot) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

### 3. Integrar en collector_home_screen.dart

Actualizar el método `_buildBody()` en `lib/screens/collector/collector_home_screen.dart`:

```dart
// Importar al inicio del archivo
import 'collector_scan_screen.dart';

// En el método _buildBody(), cambiar case 2:
Widget _buildBody() {
  switch (_currentIndex) {
    case 0:
      return _buildRoutesView();
    case 1:
      return const CollectorHistoryScreen();
    case 2:
      return const CollectorScanScreen();
    case 3:
      return _buildProfileView();
    default:
      return _buildRoutesView();
  }
}
```

// turbo
### 4. Verificar compilación

```bash
flutter analyze
```

## Estructura de Archivos

```
lib/
├── models/
│   └── scanned_panel.dart              # Modelo de panel escaneado
└── screens/
    └── collector/
        ├── collector_home_screen.dart  # Actualizado
        └── collector_scan_screen.dart  # Nueva pantalla + ScanSuccessScreen
```

## Verificación Final

- [ ] `scanned_panel.dart` creado con modelo y enums
- [ ] `collector_scan_screen.dart` creado con pantalla principal
- [ ] `ScanSuccessScreen` incluida en el mismo archivo
- [ ] `collector_home_screen.dart` actualizado
- [ ] Header muestra info del recolector
- [ ] Card de lote activo muestra contador
- [ ] Banner de éxito aparece después de escanear
- [ ] Lista de actividad reciente funciona
- [ ] Botón NFC simula escaneo (mockeado)
- [ ] Botón QR muestra mensaje "Por implementar"
- [ ] Pantalla de éxito muestra detalles del panel
- [ ] App compila sin errores

## Elementos de las Pantallas

### Pantalla Principal de Escaneo
| Elemento | Descripción |
|----------|-------------|
| Header | Logo + "Rafiki" + RECOLECTOR + nombre + avatar |
| Lote Activo | "#REQ-2025" + badge "En Proceso" |
| Contador | "Paneles Escaneados: 24" + icono QR |
| Banner Éxito | "¡Escaneo Exitoso!" + info panel vinculado |
| Actividad | Lista de paneles recientes con estado |
| Botones | "ESCANEAR NFC" (rosa) + "ESCANEAR QR" (azul) |

### Pantalla de Éxito
| Elemento | Descripción |
|----------|-------------|
| Ilustración | Círculo con check verde |
| Título | "¡Escaneo Exitoso!" |
| Info | Panel #SN-XXXX vinculado al Lote #REQ-2025 |
| Detalles | TIPO: Poli-cristalino, ESTADO: Clase A |
| Botones | "ESCANEAR OTRO PANEL" + "CERRAR LOTE" |
