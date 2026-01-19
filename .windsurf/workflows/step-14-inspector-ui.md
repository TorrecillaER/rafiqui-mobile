---
description: Crear pantallas de Inspector (UI)
---

# Pantallas del Inspector - UI

Este workflow crea las pantallas del Inspector para interactuar con el backend.

## Contexto

- **Prerequisito**: Ejecutar `/step-13-connect-inspector` primero
- **Provider**: `InspectorProvider` ya creado
- **Modelos**: `Inspection`, `Asset` ya creados

## Pasos

### 1. Actualizar pantalla Home del Inspector

Modificar `lib/screens/inspector/inspector_home_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/inspector_provider.dart';
import '../../models/asset.dart';
import '../../theme/app_colors.dart';

class InspectorHomeScreen extends StatefulWidget {
  const InspectorHomeScreen({super.key});

  @override
  State<InspectorHomeScreen> createState() => _InspectorHomeScreenState();
}

class _InspectorHomeScreenState extends State<InspectorHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InspectorProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspector'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<InspectorProvider>().loadAll(),
          ),
        ],
      ),
      body: Consumer<InspectorProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadAll(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildStatsCard(provider),
                const SizedBox(height: 24),
                _buildPendingSection(provider),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/inspector/scan'),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Escanear'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget _buildStatsCard(InspectorProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen de Inspecciones',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  icon: Icons.fact_check,
                  value: provider.totalInspections.toString(),
                  label: 'Total',
                  color: Colors.blue,
                ),
                _buildStatItem(
                  icon: Icons.recycling,
                  value: provider.reuseCount.toString(),
                  label: 'Reuso',
                  color: Colors.green,
                ),
                _buildStatItem(
                  icon: Icons.auto_delete,
                  value: provider.recycleCount.toString(),
                  label: 'Reciclaje',
                  color: Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildPendingSection(InspectorProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Paneles Pendientes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '${provider.pendingAssets.length} paneles',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (provider.pendingAssets.isEmpty)
          _buildEmptyState()
        else
          ...provider.pendingAssets.map((asset) => _buildAssetCard(asset)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.check_circle, size: 48, color: Colors.green),
            SizedBox(height: 12),
            Text('¡Todos los paneles inspeccionados!'),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetCard(Asset asset) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.solar_power, color: AppColors.primary),
        ),
        title: Text(asset.brand ?? 'Panel Solar'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(asset.model ?? 'Modelo desconocido'),
            if (asset.nfcTagId != null)
              Text(
                'NFC: ${asset.nfcTagId}',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
          ],
        ),
        trailing: ElevatedButton(
          onPressed: () {
            context.read<InspectorProvider>().selectAsset(asset);
            Navigator.pushNamed(context, '/inspector/inspect');
          },
          child: const Text('Inspeccionar'),
        ),
      ),
    );
  }
}
```

### 2. Crear pantalla de formulario de inspección

Crear `lib/screens/inspector/inspection_form_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/inspector_provider.dart';
import '../../models/inspection.dart';
import '../../theme/app_colors.dart';

class InspectionFormScreen extends StatefulWidget {
  const InspectionFormScreen({super.key});

  @override
  State<InspectionFormScreen> createState() => _InspectionFormScreenState();
}

class _InspectionFormScreenState extends State<InspectionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _voltageController = TextEditingController();
  final _ampsController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedCondition = 'GOOD';
  bool _isSubmitting = false;

  final List<Map<String, dynamic>> _conditions = [
    {'value': 'EXCELLENT', 'label': 'Excelente', 'icon': Icons.star, 'color': Colors.green},
    {'value': 'GOOD', 'label': 'Bueno', 'icon': Icons.thumb_up, 'color': Colors.blue},
    {'value': 'FAIR', 'label': 'Regular', 'icon': Icons.thumbs_up_down, 'color': Colors.orange},
    {'value': 'POOR', 'label': 'Malo', 'icon': Icons.thumb_down, 'color': Colors.red},
  ];

  @override
  void dispose() {
    _voltageController.dispose();
    _ampsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InspectorProvider>();
    final asset = provider.currentAsset;

    if (asset == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inspección')),
        body: const Center(child: Text('No hay panel seleccionado')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Inspeccionar Panel')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildAssetInfo(asset),
            const SizedBox(height: 24),
            _buildMeasurementsSection(),
            const SizedBox(height: 24),
            _buildConditionSection(),
            const SizedBox(height: 24),
            _buildNotesField(),
            const SizedBox(height: 32),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildAssetInfo(asset) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.solar_power, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  asset.brand ?? 'Panel Solar',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Modelo: ${asset.model ?? "Desconocido"}'),
            if (asset.nfcTagId != null) Text('NFC ID: ${asset.nfcTagId}'),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mediciones Eléctricas',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _voltageController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Voltaje (V)',
                  prefixIcon: Icon(Icons.electric_bolt),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Requerido';
                  final v = double.tryParse(value);
                  if (v == null || v < 0) return 'Valor inválido';
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _ampsController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amperaje (A)',
                  prefixIcon: Icon(Icons.speed),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Requerido';
                  final v = double.tryParse(value);
                  if (v == null || v < 0) return 'Valor inválido';
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildConditionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Condición Física',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _conditions.map((c) {
            final isSelected = _selectedCondition == c['value'];
            return ChoiceChip(
              selected: isSelected,
              onSelected: (s) {
                if (s) setState(() => _selectedCondition = c['value']);
              },
              avatar: Icon(c['icon'], color: isSelected ? Colors.white : c['color'], size: 18),
              label: Text(c['label']),
              selectedColor: c['color'],
              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return TextFormField(
      controller: _notesController,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Notas (opcional)',
        hintText: 'Observaciones adicionales...',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitInspection,
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
        child: _isSubmitting
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('Enviar Inspección', style: TextStyle(fontSize: 16)),
      ),
    );
  }

  Future<void> _submitInspection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final provider = context.read<InspectorProvider>();
    final success = await provider.performInspection(
      voltage: double.parse(_voltageController.text),
      amps: double.parse(_ampsController.text),
      condition: _selectedCondition,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      _showResultDialog(provider.lastInspection!);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Error al enviar inspección'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showResultDialog(Inspection inspection) {
    final isReuse = inspection.aiRecommendation == InspectionResult.reuse;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isReuse ? Icons.check_circle : Icons.recycling,
              color: isReuse ? Colors.green : Colors.orange,
              size: 32,
            ),
            const SizedBox(width: 12),
            const Text('Resultado'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (isReuse ? Colors.green : Colors.orange).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    inspection.resultLabel,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isReuse ? Colors.green : Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isReuse
                        ? 'Este panel puede ser reutilizado'
                        : 'Este panel será enviado a reciclaje',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Voltaje: ${inspection.measuredVoltage}V'),
            Text('Amperaje: ${inspection.measuredAmps}A'),
            Text('Condición: ${inspection.conditionLabel}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }
}
```

### 3. Registrar Provider y rutas en main.dart

Actualizar `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/collector_provider.dart';
import 'providers/inspector_provider.dart';
import 'screens/inspector/inspector_home_screen.dart';
import 'screens/inspector/inspection_form_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CollectorProvider()),
        ChangeNotifierProvider(create: (_) => InspectorProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

// En MaterialApp, agregar rutas:
// routes: {
//   '/inspector/home': (context) => const InspectorHomeScreen(),
//   '/inspector/inspect': (context) => const InspectionFormScreen(),
// },
```

// turbo
### 4. Verificar

```bash
flutter analyze
flutter run
```

## Estructura de Archivos

```
lib/
└── screens/
    └── inspector/
        ├── inspector_home_screen.dart
        └── inspection_form_screen.dart
```

## Verificación Final

- [ ] Home del Inspector muestra estadísticas
- [ ] Lista de paneles pendientes carga correctamente
- [ ] Seleccionar panel de la lista funciona
- [ ] Formulario de inspección valida campos
- [ ] Enviar inspección funciona
- [ ] Resultado de IA se muestra correctamente
- [ ] Navegación de vuelta al home funciona

## Flujo Completo

```
1. Inspector abre app → Home con estadísticas
2. Ve lista de paneles pendientes (COLLECTED/WAREHOUSE_RECEIVED)
3. Opción A: Selecciona panel de la lista
   Opción B: Escanea NFC (valida en backend)
4. Llena formulario: voltaje, amperaje, condición
5. POST /inspections → Backend calcula con TriageEngine
6. App muestra resultado: REUSE o RECYCLE
7. Vuelve al home con estadísticas actualizadas
```

## Validación de Estados (Recordatorio)

| Estado del Panel | ¿Puede ser inspeccionado? |
|------------------|---------------------------|
| (no existe) | ❌ No - Panel no registrado |
| COLLECTED | ✅ Sí - Fue recolectado |
| WAREHOUSE_RECEIVED | ✅ Sí - Está en almacén |
| INSPECTED | ❌ No - Ya fue inspeccionado |
| REUSED | ❌ No - Ya procesado |
| RECYCLED | ❌ No - Ya procesado |
