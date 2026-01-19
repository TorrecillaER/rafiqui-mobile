---
description: Crear pantalla de reacondicionamiento con checklist por fases para paneles READY_FOR_REUSE
---

# Step 18: Pantalla de Reacondicionamiento con Checklist

Este workflow crea una pantalla de reacondicionamiento que guía al técnico a través de las 4 fases del proceso de preparación de un panel para su segunda vida, con un checklist interactivo.

## Prerrequisitos

- [ ] App Flutter funcionando
- [ ] Estado `READY_FOR_REUSE` agregado al modelo Asset
- [ ] InspectorProvider configurado
- [ ] Rutas de navegación configuradas

---

## Paso 1: Agregar Estados Faltantes al Modelo Asset

Modificar `lib/models/asset.dart`:

### 1.1 Actualizar enum AssetStatus

```dart
enum AssetStatus {
  collected,
  warehouseReceived,
  inspecting,
  inspected,
  readyForReuse,      // ← AGREGAR
  refurbishing,       // ← AGREGAR (en proceso de reacondicionamiento)
  listedForSale,      // ← AGREGAR
  reused,
  recycled,
  artCandidate,       // ← AGREGAR
  artMinted,          // ← AGREGAR
}
```

### 1.2 Actualizar método _parseStatus

```dart
static AssetStatus _parseStatus(String? status) {
  switch (status?.toUpperCase()) {
    case 'COLLECTED':
    case 'IN_TRANSIT':
      return AssetStatus.collected;
    case 'WAREHOUSE_RECEIVED':
      return AssetStatus.warehouseReceived;
    case 'INSPECTING':
      return AssetStatus.inspecting;
    case 'INSPECTED':
      return AssetStatus.inspected;
    case 'READY_FOR_REUSE':
      return AssetStatus.readyForReuse;
    case 'REFURBISHING':
      return AssetStatus.refurbishing;
    case 'LISTED_FOR_SALE':
      return AssetStatus.listedForSale;
    case 'REUSED':
      return AssetStatus.reused;
    case 'RECYCLED':
      return AssetStatus.recycled;
    case 'ART_CANDIDATE':
      return AssetStatus.artCandidate;
    case 'ART_MINTED':
      return AssetStatus.artMinted;
    default:
      return AssetStatus.collected;
  }
}
```

### 1.3 Actualizar statusLabel

```dart
String get statusLabel {
  switch (status) {
    case AssetStatus.collected:
      return 'En Tránsito';
    case AssetStatus.warehouseReceived:
      return 'En Almacén';
    case AssetStatus.inspecting:
      return 'En Inspección';
    case AssetStatus.inspected:
      return 'Inspeccionado';
    case AssetStatus.readyForReuse:
      return 'Listo para Reuso';
    case AssetStatus.refurbishing:
      return 'En Reacondicionamiento';
    case AssetStatus.listedForSale:
      return 'En Venta';
    case AssetStatus.reused:
      return 'Reusado';
    case AssetStatus.recycled:
      return 'Reciclado';
    case AssetStatus.artCandidate:
      return 'Candidato a Arte';
    case AssetStatus.artMinted:
      return 'NFT Creado';
  }
}
```

---

## Paso 2: Crear Modelo de Checklist de Reacondicionamiento

Crear archivo `lib/models/refurbishment_checklist.dart`:

```dart
/// Modelo para el checklist de reacondicionamiento de paneles
class RefurbishmentChecklist {
  final List<RefurbishmentPhase> phases;
  
  RefurbishmentChecklist({required this.phases});
  
  /// Verifica si todas las fases están completas
  bool get isComplete => phases.every((phase) => phase.isComplete);
  
  /// Porcentaje de progreso total
  double get progressPercentage {
    if (phases.isEmpty) return 0;
    final totalSteps = phases.fold<int>(0, (sum, phase) => sum + phase.steps.length);
    final completedSteps = phases.fold<int>(0, (sum, phase) => 
      sum + phase.steps.where((s) => s.isCompleted).length);
    return completedSteps / totalSteps;
  }
  
  /// Número de pasos completados
  int get completedStepsCount => phases.fold<int>(0, (sum, phase) => 
    sum + phase.steps.where((s) => s.isCompleted).length);
  
  /// Número total de pasos
  int get totalStepsCount => phases.fold<int>(0, (sum, phase) => sum + phase.steps.length);
  
  /// Crear checklist predeterminado para reacondicionamiento
  factory RefurbishmentChecklist.defaultChecklist() {
    return RefurbishmentChecklist(
      phases: [
        RefurbishmentPhase(
          id: 'phase_1',
          title: 'Fase 1: Movimiento y Clasificación Inicial',
          icon: '🚚',
          steps: [
            RefurbishmentStep(
              id: 'step_1_1',
              title: 'Inspección de Seguridad EPI',
              description: 'Asegúrate de llevar guantes dieléctricos, calzado de seguridad y gafas de protección. Los paneles pueden generar tensión incluso estando desconectados.',
              icon: '🧤',
            ),
            RefurbishmentStep(
              id: 'step_1_2',
              title: 'Traslado a Zona de Reacondicionamiento',
              description: 'Mueve el panel utilizando ventosas industriales de succión o carros de transporte acolchados. Nunca arrastres el panel ni lo levantes por los cables de la caja de conexiones.',
              icon: '🏗️',
            ),
            RefurbishmentStep(
              id: 'step_1_3',
              title: 'Posicionamiento en Banco de Trabajo',
              description: 'Coloca el panel en una mesa de trabajo nivelada con superficie de goma o fieltro para evitar rayaduras en el vidrio o el marco de aluminio.',
              icon: '🔧',
            ),
          ],
        ),
        RefurbishmentPhase(
          id: 'phase_2',
          title: 'Fase 2: Evaluación y Limpieza Técnica',
          icon: '🧹',
          steps: [
            RefurbishmentStep(
              id: 'step_2_1',
              title: 'Limpieza Profunda del Vidrio',
              description: 'Utiliza agua desionizada y un cepillo de cerdas suaves o esponja de microfibra. Elimina restos de cal, excrementos de aves o polvo industrial. No uses químicos abrasivos.',
              icon: '💧',
            ),
            RefurbishmentStep(
              id: 'step_2_2',
              title: 'Inspección Visual de Microfisuras',
              description: 'Revisa el panel en busca de delaminación (burbujas de aire), grietas en el vidrio o manchas de quemaduras. Si es posible, usa cámara termográfica para detectar celdas defectuosas.',
              icon: '🔍',
            ),
            RefurbishmentStep(
              id: 'step_2_3',
              title: 'Limpieza del Marco y Drenajes',
              description: 'Limpia el marco de aluminio y asegúrate de que los orificios de drenaje no estén obstruidos, evitando acumulación de humedad y corrosión.',
              icon: '🪥',
            ),
          ],
        ),
        RefurbishmentPhase(
          id: 'phase_3',
          title: 'Fase 3: Mantenimiento Eléctrico y Reparación',
          icon: '⚡',
          steps: [
            RefurbishmentStep(
              id: 'step_3_1',
              title: 'Revisión de Caja de Conexiones',
              description: 'Abre la caja de conexiones (si es accesible) y verifica que los diodos de derivación (bypass) funcionen correctamente. Reemplaza los diodos si presentan signos de sobrecalentamiento.',
              icon: '📦',
            ),
            RefurbishmentStep(
              id: 'step_3_2',
              title: 'Saneamiento de Cableado y Conectores',
              description: 'Si los cables están endurecidos o los conectores MC4 están dañados, corta el tramo afectado, pela el cable y crimpa conectores nuevos de alta calidad (IP68).',
              icon: '🔌',
            ),
            RefurbishmentStep(
              id: 'step_3_3',
              title: 'Sellado de Capa Posterior (Backsheet)',
              description: 'Si la lámina trasera presenta rasguños leves, aplica cinta de reparación técnica o sellador de silicona neutra especial para paneles solares.',
              icon: '🛡️',
            ),
          ],
        ),
        RefurbishmentPhase(
          id: 'phase_4',
          title: 'Fase 4: Pruebas de Calidad y Etiquetado',
          icon: '✅',
          steps: [
            RefurbishmentStep(
              id: 'step_4_1',
              title: 'Prueba de Rendimiento (Flash Test)',
              description: 'Mide el voltaje de circuito abierto (Voc) y la corriente de cortocircuito (Isc) bajo condiciones de luz controladas. Compara los resultados con la ficha técnica original.',
              icon: '📊',
            ),
            RefurbishmentStep(
              id: 'step_4_2',
              title: 'Certificación de Segunda Vida',
              description: 'Si el panel retiene al menos el 80% de su capacidad nominal, coloca una etiqueta de "Reacondicionado" indicando la nueva potencia medida y la fecha del mantenimiento.',
              icon: '🏷️',
            ),
          ],
        ),
      ],
    );
  }
}

class RefurbishmentPhase {
  final String id;
  final String title;
  final String icon;
  final List<RefurbishmentStep> steps;
  
  RefurbishmentPhase({
    required this.id,
    required this.title,
    required this.icon,
    required this.steps,
  });
  
  bool get isComplete => steps.every((step) => step.isCompleted);
  
  int get completedCount => steps.where((s) => s.isCompleted).length;
}

class RefurbishmentStep {
  final String id;
  final String title;
  final String description;
  final String icon;
  bool isCompleted;
  
  RefurbishmentStep({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.isCompleted = false,
  });
}
```

---

## Paso 3: Crear Pantalla Principal de Reacondicionamiento

Crear archivo `lib/screens/inspector/refurbishment_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/asset.dart';
import '../../models/refurbishment_checklist.dart';
import '../../providers/inspector_provider.dart';
import '../../utils/app_theme.dart';
import 'refurbishment_phase_screen.dart';

class RefurbishmentScreen extends StatefulWidget {
  final Asset asset;
  
  const RefurbishmentScreen({super.key, required this.asset});

  @override
  State<RefurbishmentScreen> createState() => _RefurbishmentScreenState();
}

class _RefurbishmentScreenState extends State<RefurbishmentScreen> {
  late RefurbishmentChecklist _checklist;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _checklist = RefurbishmentChecklist.defaultChecklist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Reacondicionamiento'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildPanelInfo(),
          _buildProgressHeader(),
          Expanded(
            child: _buildPhasesList(),
          ),
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildPanelInfo() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.secondary.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.solar_power,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.asset.brand ?? 'Panel Solar',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Modelo: ${widget.asset.model ?? "Desconocido"}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                if (widget.asset.qrCode != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'QR: ${widget.asset.qrCode}',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'REUSO',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressHeader() {
    final progress = _checklist.progressPercentage;
    final completed = _checklist.completedStepsCount;
    final total = _checklist.totalStepsCount;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progreso del Reacondicionamiento',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                '$completed / $total pasos',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress == 1.0 ? Colors.green : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).toInt()}% completado',
            style: TextStyle(
              color: progress == 1.0 ? Colors.green : AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhasesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _checklist.phases.length,
      itemBuilder: (context, index) {
        final phase = _checklist.phases[index];
        return _buildPhaseCard(phase, index);
      },
    );
  }

  Widget _buildPhaseCard(RefurbishmentPhase phase, int index) {
    final isComplete = phase.isComplete;
    final completedCount = phase.completedCount;
    final totalCount = phase.steps.length;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isComplete ? Colors.green : Colors.grey.shade200,
          width: isComplete ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openPhaseDetail(phase, index),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Phase icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isComplete 
                      ? Colors.green.withOpacity(0.15)
                      : AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      phase.icon,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Phase info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        phase.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            isComplete ? Icons.check_circle : Icons.radio_button_unchecked,
                            size: 16,
                            color: isComplete ? Colors.green : Colors.grey,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$completedCount de $totalCount pasos completados',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Arrow
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openPhaseDetail(RefurbishmentPhase phase, int phaseIndex) async {
    final result = await Navigator.push<RefurbishmentPhase>(
      context,
      MaterialPageRoute(
        builder: (context) => RefurbishmentPhaseScreen(
          phase: phase,
          phaseNumber: phaseIndex + 1,
          totalPhases: _checklist.phases.length,
        ),
      ),
    );
    
    if (result != null) {
      setState(() {
        _checklist.phases[phaseIndex] = result;
      });
    }
  }

  Widget _buildBottomButton() {
    final isComplete = _checklist.isComplete;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: isComplete && !_isSubmitting ? _completeRefurbishment : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isComplete ? Colors.green : Colors.grey.shade300,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: isComplete ? 4 : 0,
            ),
            child: _isSubmitting
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isComplete ? Icons.check_circle : Icons.lock,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isComplete 
                        ? 'Marcar Listo para Segunda Vida'
                        : 'Completa todos los pasos',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }

  Future<void> _completeRefurbishment() async {
    setState(() => _isSubmitting = true);
    
    final provider = context.read<InspectorProvider>();
    
    // Llamar al backend para cambiar estado a LISTED_FOR_SALE
    final success = await provider.completeRefurbishment(widget.asset.id);
    
    if (!mounted) return;
    
    setState(() => _isSubmitting = false);
    
    if (success) {
      _showSuccessDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Error al completar reacondicionamiento'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 50,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '¡Panel Listo!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'El panel ha sido marcado como listo para su segunda vida y está disponible en el marketplace.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.link, size: 16, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'Registrado en Blockchain',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to scan screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Continuar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## Paso 4: Crear Pantalla de Detalle de Fase

Crear archivo `lib/screens/inspector/refurbishment_phase_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../models/refurbishment_checklist.dart';
import '../../utils/app_theme.dart';

class RefurbishmentPhaseScreen extends StatefulWidget {
  final RefurbishmentPhase phase;
  final int phaseNumber;
  final int totalPhases;
  
  const RefurbishmentPhaseScreen({
    super.key,
    required this.phase,
    required this.phaseNumber,
    required this.totalPhases,
  });

  @override
  State<RefurbishmentPhaseScreen> createState() => _RefurbishmentPhaseScreenState();
}

class _RefurbishmentPhaseScreenState extends State<RefurbishmentPhaseScreen> {
  late RefurbishmentPhase _phase;
  int _currentStepIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _phase = widget.phase;
    // Find first incomplete step
    for (int i = 0; i < _phase.steps.length; i++) {
      if (!_phase.steps[i].isCompleted) {
        _currentStepIndex = i;
        break;
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Fase ${widget.phaseNumber} de ${widget.totalPhases}'),
        backgroundColor: AppColors.oxfordBlue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context, _phase),
        ),
      ),
      body: Column(
        children: [
          _buildPhaseHeader(),
          _buildStepIndicator(),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _currentStepIndex = index);
              },
              itemCount: _phase.steps.length,
              itemBuilder: (context, index) {
                return _buildStepCard(_phase.steps[index], index);
              },
            ),
          ),
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildPhaseHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.oxfordBlue,
            AppColors.oxfordBlue.withOpacity(0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          Text(
            _phase.icon,
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 12),
          Text(
            _phase.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${_phase.completedCount} de ${_phase.steps.length} pasos completados',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_phase.steps.length, (index) {
          final step = _phase.steps[index];
          final isActive = index == _currentStepIndex;
          final isCompleted = step.isCompleted;
          
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 32 : 12,
            height: 12,
            decoration: BoxDecoration(
              color: isCompleted 
                ? Colors.green 
                : isActive 
                  ? AppColors.primary 
                  : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(6),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepCard(RefurbishmentStep step, int index) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Step number and icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: step.isCompleted 
                ? Colors.green.withOpacity(0.15)
                : AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: step.isCompleted ? Colors.green : AppColors.primary,
                width: 3,
              ),
            ),
            child: Center(
              child: step.isCompleted
                ? const Icon(Icons.check, color: Colors.green, size: 40)
                : Text(
                    step.icon,
                    style: const TextStyle(fontSize: 36),
                  ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Step title
          Text(
            'Paso ${index + 1}',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            step.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          // Description card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Instrucciones',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  step.description,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Complete step button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () => _toggleStepCompletion(index),
              icon: Icon(
                step.isCompleted ? Icons.undo : Icons.check_circle,
                size: 24,
              ),
              label: Text(
                step.isCompleted ? 'Desmarcar Paso' : 'Marcar como Completado',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: step.isCompleted ? Colors.grey : Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleStepCompletion(int index) {
    setState(() {
      _phase.steps[index].isCompleted = !_phase.steps[index].isCompleted;
    });
    
    // Auto-advance to next step if completed
    if (_phase.steps[index].isCompleted && index < _phase.steps.length - 1) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Previous button
            if (_currentStepIndex > 0)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Anterior'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            if (_currentStepIndex > 0) const SizedBox(width: 12),
            
            // Next/Done button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  if (_currentStepIndex < _phase.steps.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    Navigator.pop(context, _phase);
                  }
                },
                icon: Icon(
                  _currentStepIndex < _phase.steps.length - 1 
                    ? Icons.arrow_forward 
                    : Icons.done_all,
                ),
                label: Text(
                  _currentStepIndex < _phase.steps.length - 1 
                    ? 'Siguiente' 
                    : 'Finalizar Fase',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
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

---

## Paso 5: Actualizar InspectorProvider

Agregar método en `lib/providers/inspector_provider.dart`:

```dart
/// Buscar asset por QR y validar para reacondicionamiento
Future<bool> findAssetForRefurbishment(String qrCode) async {
  _isLoading = true;
  _error = null;
  notifyListeners();

  final response = await _inspectionService.findAssetByQrCode(qrCode);
  
  _isLoading = false;

  if (response.success && response.data != null) {
    final asset = response.data!;
    
    // Verificar si está listo para reuso
    if (asset.status == AssetStatus.readyForReuse) {
      _currentAsset = asset;
      notifyListeners();
      return true;
    } else {
      _error = 'Este panel no está listo para reacondicionamiento. Estado: ${asset.statusLabel}';
      notifyListeners();
      return false;
    }
  } else {
    _error = response.error ?? 'Panel no encontrado';
    notifyListeners();
    return false;
  }
}

/// Completar reacondicionamiento y cambiar estado a LISTED_FOR_SALE
Future<bool> completeRefurbishment(String assetId) async {
  _isLoading = true;
  _error = null;
  notifyListeners();

  final response = await _inspectionService.completeRefurbishment(assetId);
  
  _isLoading = false;

  if (response.success) {
    _currentAsset = null;
    notifyListeners();
    return true;
  } else {
    _error = response.error ?? 'Error al completar reacondicionamiento';
    notifyListeners();
    return false;
  }
}
```

---

## Paso 6: Actualizar InspectionService

Agregar método en `lib/services/inspection_service.dart`:

```dart
/// Completar reacondicionamiento - cambia estado a LISTED_FOR_SALE
Future<ApiResponse<bool>> completeRefurbishment(String assetId) async {
  try {
    await client.post('/assets/$assetId/complete-refurbishment');
    return ApiResponse.success(true);
  } catch (e) {
    return ApiResponse.error('Error al completar reacondicionamiento: ${e.toString()}');
  }
}
```

---

## Paso 7: Actualizar Lógica de Escaneo

Modificar `lib/screens/inspector/inspector_scan_screen.dart` para detectar paneles READY_FOR_REUSE:

En el método `_processQrCode`, agregar lógica para redirigir según el estado:

```dart
Future<void> _processQrCode(String qrCode) async {
  setState(() => _isScanning = true);
  
  final provider = context.read<InspectorProvider>();
  
  // Primero buscar el asset para ver su estado
  final asset = await provider.getAssetByQrCode(qrCode);
  
  if (!mounted) return;
  setState(() => _isScanning = false);
  
  if (asset == null) {
    _showErrorDialog('Panel no encontrado en los registros.', qrCode);
    return;
  }
  
  // Redirigir según el estado
  switch (asset.status) {
    case AssetStatus.collected:
    case AssetStatus.warehouseReceived:
    case AssetStatus.inspecting:
      // Panel para inspección
      provider.selectAsset(asset);
      Navigator.pushNamed(context, '/inspector/inspect');
      break;
      
    case AssetStatus.readyForReuse:
      // Panel para reacondicionamiento
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RefurbishmentScreen(asset: asset),
        ),
      );
      break;
      
    case AssetStatus.inspected:
    case AssetStatus.listedForSale:
    case AssetStatus.reused:
    case AssetStatus.recycled:
      _showErrorDialog(
        'Este panel ya fue procesado. Estado: ${asset.statusLabel}',
        qrCode,
      );
      break;
      
    default:
      _showErrorDialog(
        'Estado no válido para esta operación: ${asset.statusLabel}',
        qrCode,
      );
  }
}
```

---

## Paso 8: Registrar Rutas

En el archivo de rutas, agregar:

```dart
import 'screens/inspector/refurbishment_screen.dart';
import 'screens/inspector/refurbishment_phase_screen.dart';

// Las rutas se manejan con Navigator.push directamente
// ya que RefurbishmentScreen requiere el asset como parámetro
```

---

## Verificación

### Probar el flujo completo

1. Crear un asset con estado `READY_FOR_REUSE` en la BD
2. Ejecutar la app: `flutter run`
3. Ir a Inspector > Escanear
4. Escanear el QR del panel
5. Verificar que se abre la pantalla de reacondicionamiento
6. Completar las 4 fases (11 pasos en total)
7. Presionar "Marcar Listo para Segunda Vida"
8. Verificar el diálogo de éxito

### Casos de prueba

| Estado del Panel | Resultado Esperado |
|-----------------|-------------------|
| COLLECTED | Abre formulario de inspección |
| READY_FOR_REUSE | Abre pantalla de reacondicionamiento |
| LISTED_FOR_SALE | Error: "Ya fue procesado" |
| RECYCLED | Error: "Ya fue procesado" |
