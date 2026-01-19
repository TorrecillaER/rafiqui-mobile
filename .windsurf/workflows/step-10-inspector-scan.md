---
description: Crear pantalla de inspección con formulario y feedback aleatorio
---

# Crear Pantalla de Inspección del Inspector

Este workflow implementa la pantalla de inspección con escaneo QR/NFC, formulario de inspección y feedback de resultado aleatorio.

## Contexto

La pantalla de inspección incluye:
- Opciones de escaneo: QR o NFC (mockeado)
- Formulario de inspección con 3 pasos:
  1. ESTADO (Condición física)
  2. ELECTRICIDAD (Mediciones)
  3. EVIDENCIA (Foto)
- Toggle de "Potencial Artístico"
- Botón "Cancelar Inspección"
- Pantalla de resultado con veredicto aleatorio:
  - VERDE (Reuso Directo)
  - AMARILLO (Reciclaje)
  - ROSA (Potencial Artístico)

## Pasos

### 1. Crear modelo de inspección

Crear archivo `lib/models/inspection.dart`:

```dart
import 'dart:math';
import 'package:flutter/material.dart';

enum PhysicalCondition {
  intact,       // Intacto
  brokenGlass,  // Vidrio Roto
  damagedFrame, // Marco Dañado
  burned,       // Quemadura
}

extension PhysicalConditionExtension on PhysicalCondition {
  String get displayName {
    switch (this) {
      case PhysicalCondition.intact:
        return 'Intacto';
      case PhysicalCondition.brokenGlass:
        return 'Vidrio Roto';
      case PhysicalCondition.damagedFrame:
        return 'Marco Dañado';
      case PhysicalCondition.burned:
        return 'Quemadura';
    }
  }

  IconData get icon {
    switch (this) {
      case PhysicalCondition.intact:
        return Icons.check_circle_outline;
      case PhysicalCondition.brokenGlass:
        return Icons.broken_image_outlined;
      case PhysicalCondition.damagedFrame:
        return Icons.crop_square;
      case PhysicalCondition.burned:
        return Icons.local_fire_department_outlined;
    }
  }
}

enum InspectionVerdict {
  reuse,     // Verde - Reuso Directo
  recycling, // Amarillo - Reciclaje
  art,       // Rosa - Potencial Artístico
}

extension InspectionVerdictExtension on InspectionVerdict {
  String get displayName {
    switch (this) {
      case InspectionVerdict.reuse:
        return 'VERDE';
      case InspectionVerdict.recycling:
        return 'AMARILLO';
      case InspectionVerdict.art:
        return 'ROSA';
    }
  }

  String get subtitle {
    switch (this) {
      case InspectionVerdict.reuse:
        return 'REUSO DIRECTO';
      case InspectionVerdict.recycling:
        return 'RECICLAJE';
      case InspectionVerdict.art:
        return 'POTENCIAL ARTÍSTICO';
    }
  }

  String get nextStep {
    switch (this) {
      case InspectionVerdict.reuse:
        return 'Limpiar panel y mover a ZONA A.';
      case InspectionVerdict.recycling:
        return 'Desmontar componentes y mover a ZONA B.';
      case InspectionVerdict.art:
        return 'Fotografiar detalles y mover a ZONA C.';
    }
  }

  String get zoneLabel {
    switch (this) {
      case InspectionVerdict.reuse:
        return 'ZONA A';
      case InspectionVerdict.recycling:
        return 'ZONA B';
      case InspectionVerdict.art:
        return 'ZONA C';
    }
  }

  Color get primaryColor {
    switch (this) {
      case InspectionVerdict.reuse:
        return const Color(0xFF10B981); // Green
      case InspectionVerdict.recycling:
        return const Color(0xFFF59E0B); // Amber
      case InspectionVerdict.art:
        return const Color(0xFFE6086A); // Pink
    }
  }

  Color get backgroundColor {
    switch (this) {
      case InspectionVerdict.reuse:
        return const Color(0xFF10B981);
      case InspectionVerdict.recycling:
        return const Color(0xFFF59E0B);
      case InspectionVerdict.art:
        return const Color(0xFFE6086A);
    }
  }

  int get estimatedLifePercent {
    switch (this) {
      case InspectionVerdict.reuse:
        return 90;
      case InspectionVerdict.recycling:
        return 30;
      case InspectionVerdict.art:
        return 15;
    }
  }

  String get confidence {
    switch (this) {
      case InspectionVerdict.reuse:
        return 'Alta';
      case InspectionVerdict.recycling:
        return 'Media';
      case InspectionVerdict.art:
        return 'Alta';
    }
  }

  // Generate random verdict
  static InspectionVerdict random() {
    final random = Random();
    return InspectionVerdict.values[random.nextInt(InspectionVerdict.values.length)];
  }
}

class Inspection {
  final String panelId;
  final String lotId;
  final PhysicalCondition? condition;
  final bool hasArtisticPotential;
  final String? inspectorNote;
  final double? voltageVoc;
  final double? amperageIsc;
  final String? photoPath;
  final InspectionVerdict? verdict;
  final DateTime? inspectedAt;

  Inspection({
    required this.panelId,
    required this.lotId,
    this.condition,
    this.hasArtisticPotential = false,
    this.inspectorNote,
    this.voltageVoc,
    this.amperageIsc,
    this.photoPath,
    this.verdict,
    this.inspectedAt,
  });

  Inspection copyWith({
    String? panelId,
    String? lotId,
    PhysicalCondition? condition,
    bool? hasArtisticPotential,
    String? inspectorNote,
    double? voltageVoc,
    double? amperageIsc,
    String? photoPath,
    InspectionVerdict? verdict,
    DateTime? inspectedAt,
  }) {
    return Inspection(
      panelId: panelId ?? this.panelId,
      lotId: lotId ?? this.lotId,
      condition: condition ?? this.condition,
      hasArtisticPotential: hasArtisticPotential ?? this.hasArtisticPotential,
      inspectorNote: inspectorNote ?? this.inspectorNote,
      voltageVoc: voltageVoc ?? this.voltageVoc,
      amperageIsc: amperageIsc ?? this.amperageIsc,
      photoPath: photoPath ?? this.photoPath,
      verdict: verdict ?? this.verdict,
      inspectedAt: inspectedAt ?? this.inspectedAt,
    );
  }
}
```

### 2. Crear pantalla de escaneo/inspección

Crear archivo `lib/screens/inspector/inspector_scan_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/inspection.dart';

class InspectorScanScreen extends StatefulWidget {
  const InspectorScanScreen({super.key});

  @override
  State<InspectorScanScreen> createState() => _InspectorScanScreenState();
}

class _InspectorScanScreenState extends State<InspectorScanScreen> {
  bool _isInspecting = false;
  Inspection? _currentInspection;

  void _startScan(bool isNfc) {
    // Simulate scan - generate random panel ID
    final panelId = 'MX-${8000 + DateTime.now().millisecond}';
    
    setState(() {
      _isInspecting = true;
      _currentInspection = Inspection(
        panelId: panelId,
        lotId: 'MX-2023-A9',
      );
    });

    // Navigate to inspection form
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InspectionFormScreen(
          inspection: _currentInspection!,
          onComplete: (inspection) {
            _showResult(inspection);
          },
          onCancel: () {
            setState(() {
              _isInspecting = false;
              _currentInspection = null;
            });
          },
        ),
      ),
    );
  }

  void _showResult(Inspection inspection) {
    // Generate random verdict
    final verdict = InspectionVerdictExtension.random();
    final completedInspection = inspection.copyWith(
      verdict: verdict,
      inspectedAt: DateTime.now(),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => InspectionResultScreen(
          inspection: completedInspection,
          onConfirm: () {
            Navigator.pop(context);
            setState(() {
              _isInspecting = false;
              _currentInspection = null;
            });
          },
          onError: () {
            // TODO: Report error
            Navigator.pop(context);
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
              child: _buildScanOptions(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.recycling,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'rafiki',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'INSPECTOR',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.menu),
            color: AppColors.textPrimary,
          ),
        ],
      ),
    );
  }

  Widget _buildScanOptions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Context card
          Container(
            padding: const EdgeInsets.all(16),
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
                        'CONTEXTO ACTUAL',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Lote #REQ-2025',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Planta Norte • Recepción',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.inventory_2,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          // Scanner illustration
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondary.withOpacity(0.1),
            ),
            child: Center(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primary,
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.nfc,
                        size: 50,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Listo para escanear',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Instructions
          const Text(
            'Acerca el celular al NFC del panel',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Mantén el dispositivo cerca de la etiqueta hasta sentir la vibración.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          // Scan buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _startScan(true),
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
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _startScan(false),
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
          const SizedBox(height: 16),
          // Manual entry
          TextButton.icon(
            onPressed: () {
              _showManualEntryDialog();
            },
            icon: const Icon(Icons.keyboard),
            label: const Text('Ingresar ID Manualmente'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              // Report issue
            },
            child: const Text(
              '¿Problemas con el tag? Reportar Incidencia',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showManualEntryDialog() {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ingresar ID Manualmente'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Ej: MX-8291',
            labelText: 'ID del Panel',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Navigator.pop(context);
                setState(() {
                  _isInspecting = true;
                  _currentInspection = Inspection(
                    panelId: controller.text,
                    lotId: 'MX-2023-A9',
                  );
                });
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => InspectionFormScreen(
                      inspection: _currentInspection!,
                      onComplete: (inspection) {
                        _showResult(inspection);
                      },
                      onCancel: () {
                        setState(() {
                          _isInspecting = false;
                          _currentInspection = null;
                        });
                      },
                    ),
                  ),
                );
              }
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }
}

// Inspection Form Screen
class InspectionFormScreen extends StatefulWidget {
  final Inspection inspection;
  final Function(Inspection) onComplete;
  final VoidCallback onCancel;

  const InspectionFormScreen({
    super.key,
    required this.inspection,
    required this.onComplete,
    required this.onCancel,
  });

  @override
  State<InspectionFormScreen> createState() => _InspectionFormScreenState();
}

class _InspectionFormScreenState extends State<InspectionFormScreen> {
  int _currentStep = 0;
  PhysicalCondition? _selectedCondition;
  bool _hasArtisticPotential = false;
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _voltageController = TextEditingController(text: '00.0');
  final TextEditingController _amperageController = TextEditingController(text: '0.00');
  bool _hasPhoto = false;

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else {
      _submitInspection();
    }
  }

  void _submitInspection() {
    final updatedInspection = widget.inspection.copyWith(
      condition: _selectedCondition,
      hasArtisticPotential: _hasArtisticPotential,
      inspectorNote: _noteController.text.isNotEmpty ? _noteController.text : null,
      voltageVoc: double.tryParse(_voltageController.text),
      amperageIsc: double.tryParse(_amperageController.text),
      photoPath: _hasPhoto ? 'mock_photo_path' : null,
    );
    
    widget.onComplete(updatedInspection);
  }

  void _cancelInspection() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Inspección'),
        content: const Text('¿Estás seguro de que deseas cancelar esta inspección? Se perderán los datos ingresados.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              widget.onCancel();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Cancelar Inspección'),
          ),
        ],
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
            _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildCurrentStep(),
              ),
            ),
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: _cancelInspection,
            icon: const Icon(Icons.arrow_back),
            color: AppColors.textPrimary,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RAFIKI INDUSTRIAL',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              Text(
                'PANEL #${widget.inspection.panelId}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.oxfordBlue,
                  child: const Icon(Icons.person, size: 14, color: Colors.white),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Insp. Raul',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _buildStepDot(0, 'ESTADO'),
          _buildStepLine(0),
          _buildStepDot(1, 'ELECTRICIDAD'),
          _buildStepLine(1),
          _buildStepDot(2, 'EVIDENCIA'),
        ],
      ),
    );
  }

  Widget _buildStepDot(int step, String label) {
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;
    
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppColors.secondary : Colors.grey.shade200,
            shape: BoxShape.circle,
            border: isCurrent ? Border.all(color: AppColors.oxfordBlue, width: 2) : null,
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey.shade500,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: isActive ? AppColors.textPrimary : Colors.grey.shade400,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int afterStep) {
    final isActive = _currentStep > afterStep;
    
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        color: isActive ? AppColors.secondary : Colors.grey.shade200,
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildConditionStep();
      case 1:
        return _buildElectricityStep();
      case 2:
        return _buildEvidenceStep();
      default:
        return _buildConditionStep();
    }
  }

  Widget _buildConditionStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.settings, color: AppColors.secondary, size: 20),
            const SizedBox(width: 8),
            const Text(
              'CONDICIÓN FÍSICA',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Condition options
        Row(
          children: [
            Expanded(
              child: _buildConditionOption(PhysicalCondition.intact),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildConditionOption(PhysicalCondition.brokenGlass),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildConditionOption(PhysicalCondition.damagedFrame),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildConditionOption(PhysicalCondition.burned),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Artistic potential toggle
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.palette,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿Potencial Artístico?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Marca si tiene valor estético',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _hasArtisticPotential,
                onChanged: (value) {
                  setState(() {
                    _hasArtisticPotential = value;
                  });
                },
                activeColor: AppColors.secondary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Inspector note
        Text(
          'NOTA DEL INSPECTOR',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Describe detalles únicos, patrones o colores...',
              hintStyle: TextStyle(color: Colors.grey.shade400),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConditionOption(PhysicalCondition condition) {
    final isSelected = _selectedCondition == condition;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCondition = condition;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary.withOpacity(0.15) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.secondary : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Stack(
              children: [
                Icon(
                  condition.icon,
                  size: 32,
                  color: isSelected ? AppColors.secondary : Colors.grey.shade400,
                ),
                if (isSelected)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              condition.displayName,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.oxfordBlue : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildElectricityStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.bolt, color: AppColors.secondary, size: 20),
            const SizedBox(width: 8),
            const Text(
              'MEDICIÓN ELÉCTRICA',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildMeasurementInput(
                'VOLTAJE (VOC)',
                _voltageController,
                'V',
                Icons.bolt,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMeasurementInput(
                'AMPERAJE (ISC)',
                _amperageController,
                'A',
                Icons.electric_bolt,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.secondary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Conecta el multímetro al panel para obtener las mediciones.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.oxfordBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMeasurementInput(
    String label,
    TextEditingController controller,
    String unit,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              const Spacer(),
              Icon(icon, size: 16, color: AppColors.secondary),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.camera_alt, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            const Text(
              'EVIDENCIA',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _hasPhoto = true;
                  });
                },
                child: Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _hasPhoto ? Icons.check_circle : Icons.camera_alt,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _hasPhoto ? 'FOTO TOMADA' : 'TOMAR FOTO',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_outlined,
                      color: Colors.grey.shade400,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _hasPhoto ? '1 FOTO' : 'SIN FOTO',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(Icons.info_outline, size: 16, color: Colors.grey.shade400),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Asegura que la etiqueta de especificaciones sea legible.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _nextStep,
                icon: Icon(
                  _currentStep == 2 ? Icons.check : Icons.arrow_forward,
                  size: 20,
                ),
                label: Text(_currentStep == 2 ? 'GUARDAR DATOS' : 'SIGUIENTE'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: IconButton(
                onPressed: () {
                  // Open chat
                },
                icon: const Icon(Icons.chat_bubble_outline),
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    _voltageController.dispose();
    _amperageController.dispose();
    super.dispose();
  }
}

// Inspection Result Screen
class InspectionResultScreen extends StatelessWidget {
  final Inspection inspection;
  final VoidCallback onConfirm;
  final VoidCallback onError;

  const InspectionResultScreen({
    super.key,
    required this.inspection,
    required this.onConfirm,
    required this.onError,
  });

  @override
  Widget build(BuildContext context) {
    final verdict = inspection.verdict!;
    
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Column(
        children: [
          // Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'R',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          children: [
                            TextSpan(
                              text: 'RAFIKI ',
                              style: TextStyle(color: AppColors.textPrimary),
                            ),
                            TextSpan(
                              text: 'INSPECTOR',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'LOTE: ${inspection.lotId}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.settings_outlined),
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
          // Result card
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Verdict banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    decoration: BoxDecoration(
                      color: verdict.backgroundColor,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(32),
                        bottomRight: Radius.circular(32),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Check icon
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'VEREDICTO AI',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.8),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          verdict.displayName,
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            verdict.subtitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Stats row
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'VIDA ÚTIL EST.',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade500,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${verdict.estimatedLifePercent}%',
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 50,
                                color: Colors.grey.shade200,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'CONFIANZA',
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
                                          Icon(
                                            Icons.verified,
                                            color: verdict.primaryColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            verdict.confidence,
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: verdict.primaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Next step card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'SIGUIENTE PASO',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    height: 1.3,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: verdict.nextStep.split(verdict.zoneLabel)[0],
                                    ),
                                    TextSpan(
                                      text: verdict.zoneLabel,
                                      style: const TextStyle(
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    TextSpan(
                                      text: verdict.nextStep.split(verdict.zoneLabel).length > 1
                                          ? verdict.nextStep.split(verdict.zoneLabel)[1]
                                          : '',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Technical diagnosis
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DIAGNÓSTICO TÉCNICO',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDiagnosticItem(
                                      Icons.grid_view,
                                      'INTEGRIDAD',
                                      inspection.condition?.displayName ?? 'N/A',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildDiagnosticItem(
                                      Icons.bolt,
                                      'OUTPUT',
                                      '${inspection.voltageVoc ?? 0}V',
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
                ],
              ),
            ),
          ),
          // Bottom actions
          Container(
            padding: const EdgeInsets.all(20),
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
              child: Row(
                children: [
                  // Error button
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      onPressed: onError,
                      icon: const Icon(Icons.error_outline),
                      color: Colors.grey.shade600,
                      tooltip: 'Reportar Error',
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Confirm button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onConfirm,
                      icon: const Icon(Icons.arrow_forward, size: 20),
                      label: const Text('CONFIRMAR'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.oxfordBlue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosticItem(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: Colors.grey.shade400),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
```

// turbo
### 3. Verificar compilación

```bash
flutter analyze
```

## Estructura de Archivos

```
lib/
├── models/
│   └── inspection.dart                     # Modelo de inspección y veredictos
└── screens/
    └── inspector/
        └── inspector_scan_screen.dart      # Pantalla de escaneo + formulario + resultado
```

## Verificación Final

- [ ] `inspection.dart` creado con modelos y enums
- [ ] `inspector_scan_screen.dart` creado con 3 pantallas internas
- [ ] Opciones de escaneo NFC y QR funcionan (mockeadas)
- [ ] Formulario de inspección tiene 3 pasos
- [ ] Step 1: Condición física con 4 opciones + toggle artístico
- [ ] Step 2: Mediciones eléctricas (voltaje, amperaje)
- [ ] Step 3: Evidencia (tomar foto)
- [ ] Botón "Cancelar Inspección" muestra confirmación
- [ ] Resultado muestra veredicto aleatorio (VERDE/AMARILLO/ROSA)
- [ ] Pantalla de resultado muestra siguiente paso
- [ ] Botones ERROR y CONFIRMAR funcionan
- [ ] App compila sin errores

## Flujo de Inspección

```
[Escanear NFC/QR]
       │
       ▼
[Formulario de Inspección]
       │
       ├── Paso 1: ESTADO (Condición física)
       │   - Intacto / Vidrio Roto / Marco Dañado / Quemadura
       │   - Toggle: ¿Potencial Artístico?
       │   - Nota del inspector
       │
       ├── Paso 2: ELECTRICIDAD
       │   - Voltaje (VOC)
       │   - Amperaje (ISC)
       │
       └── Paso 3: EVIDENCIA
           - Tomar foto
           │
           ▼
[Resultado - Veredicto Aleatorio]
       │
       ├── VERDE (Reuso Directo) → ZONA A
       ├── AMARILLO (Reciclaje) → ZONA B
       └── ROSA (Potencial Artístico) → ZONA C
```

## Veredictos Aleatorios

| Veredicto | Color | Acción | Zona |
|-----------|-------|--------|------|
| VERDE | #10B981 | Reuso Directo | ZONA A |
| AMARILLO | #F59E0B | Reciclaje | ZONA B |
| ROSA | #E6086A | Potencial Artístico | ZONA C |
