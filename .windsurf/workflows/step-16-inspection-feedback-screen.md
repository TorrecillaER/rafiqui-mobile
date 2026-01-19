---
description: Crear pantalla de feedback de inspección con resultado aleatorio y animación de carga
---

# Step 16: Pantalla de Feedback de Inspección

Este workflow crea una nueva pantalla de feedback que muestra una animación de carga simulando el procesamiento de datos, y luego muestra aleatoriamente el resultado (Reciclaje, Reutilización o Candidato a Arte).

## Prerrequisitos

- [ ] App Flutter funcionando
- [ ] Formulario de inspección existente (`inspection_form_screen.dart`)
- [ ] InspectorProvider configurado
- [ ] Rutas de navegación configuradas

---

## Paso 1: Agregar Resultado ART al Modelo de Inspección

Modificar `lib/models/inspection.dart`:

```dart
enum InspectionResult {
  reuse,
  recycle,
  art,      // ← AGREGAR
  pending,
}
```

Actualizar el método `_parseResult`:

```dart
static InspectionResult _parseResult(String? result) {
  switch (result?.toUpperCase()) {
    case 'REUSE':
      return InspectionResult.reuse;
    case 'RECYCLE':
      return InspectionResult.recycle;
    case 'ART':
      return InspectionResult.art;
    default:
      return InspectionResult.pending;
  }
}
```

Actualizar `resultLabel`:

```dart
String get resultLabel {
  switch (aiRecommendation) {
    case InspectionResult.reuse:
      return 'Apto para Reuso';
    case InspectionResult.recycle:
      return 'Enviar a Reciclaje';
    case InspectionResult.art:
      return 'Candidato a Arte';
    case InspectionResult.pending:
      return 'Pendiente';
  }
}
```

---

## Paso 2: Crear Pantalla de Feedback

Crear archivo `lib/screens/inspector/inspection_feedback_screen.dart`:

```dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/inspection.dart';

class InspectionFeedbackScreen extends StatefulWidget {
  final Inspection? inspection;
  
  const InspectionFeedbackScreen({
    super.key,
    this.inspection,
  });

  @override
  State<InspectionFeedbackScreen> createState() => _InspectionFeedbackScreenState();
}

class _InspectionFeedbackScreenState extends State<InspectionFeedbackScreen>
    with SingleTickerProviderStateMixin {
  
  bool _isProcessing = true;
  late InspectionResult _result;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  
  // Mensajes de procesamiento
  final List<String> _processingMessages = [
    'Analizando datos del panel...',
    'Evaluando condición física...',
    'Calculando eficiencia energética...',
    'Procesando mediciones eléctricas...',
    'Consultando base de datos...',
    'Generando recomendación...',
  ];
  
  int _currentMessageIndex = 0;
  Timer? _messageTimer;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    
    // Iniciar animación de mensajes
    _startMessageRotation();
    
    // Simular procesamiento y mostrar resultado
    _simulateProcessing();
  }

  void _startMessageRotation() {
    _messageTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (_isProcessing && mounted) {
        setState(() {
          _currentMessageIndex = (_currentMessageIndex + 1) % _processingMessages.length;
        });
      }
    });
  }

  Future<void> _simulateProcessing() async {
    // Simular tiempo de procesamiento (2-4 segundos)
    final processingTime = 2000 + Random().nextInt(2000);
    await Future.delayed(Duration(milliseconds: processingTime));
    
    if (!mounted) return;
    
    // Generar resultado aleatorio
    final results = [
      InspectionResult.reuse,
      InspectionResult.recycle,
      InspectionResult.art,
    ];
    
    // Pesos: 40% reuso, 40% reciclaje, 20% arte
    final random = Random().nextDouble();
    if (random < 0.4) {
      _result = InspectionResult.reuse;
    } else if (random < 0.8) {
      _result = InspectionResult.recycle;
    } else {
      _result = InspectionResult.art;
    }
    
    setState(() {
      _isProcessing = false;
    });
    
    _messageTimer?.cancel();
    _animationController.forward();
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: _isProcessing ? _buildProcessingView() : _buildResultView(),
      ),
    );
  }

  Widget _buildProcessingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animación de carga
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    strokeWidth: 6,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary.withOpacity(0.3),
                    ),
                  ),
                ),
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    strokeWidth: 4,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
                const Icon(
                  Icons.solar_power,
                  size: 40,
                  color: AppColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 48),
            
            // Título
            const Text(
              'Procesando Inspección',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
            // Mensaje animado
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                _processingMessages[_currentMessageIndex],
                key: ValueKey<int>(_currentMessageIndex),
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 48),
            
            // Indicador de progreso con puntos
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentMessageIndex % 3 == index
                        ? AppColors.primary
                        : AppColors.primary.withOpacity(0.3),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView() {
    final resultData = _getResultData();
    
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono de resultado
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: resultData['color'].withOpacity(0.15),
                  border: Border.all(
                    color: resultData['color'],
                    width: 4,
                  ),
                ),
                child: Icon(
                  resultData['icon'],
                  size: 70,
                  color: resultData['color'],
                ),
              ),
              const SizedBox(height: 32),
              
              // Título del resultado
              Text(
                resultData['title'],
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: resultData['color'],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              
              // Descripción
              Text(
                resultData['description'],
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // Badge de estado
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: resultData['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: resultData['color'].withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: resultData['color'],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Registrado en Blockchain',
                      style: TextStyle(
                        color: resultData['color'],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              
              // Información adicional
              if (widget.inspection != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow('Voltaje', '${widget.inspection!.measuredVoltage}V'),
                      const Divider(height: 16),
                      _buildInfoRow('Amperaje', '${widget.inspection!.measuredAmps}A'),
                      const Divider(height: 16),
                      _buildInfoRow('Condición', widget.inspection!.conditionLabel),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
              
              // Botón cerrar
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _closeAndReturn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: resultData['color'],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Continuar Escaneando',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Botón secundario
              TextButton(
                onPressed: () => Navigator.of(context).popUntil(
                  (route) => route.settings.name == '/inspector/home' || route.isFirst,
                ),
                child: const Text(
                  'Volver al Inicio',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _getResultData() {
    switch (_result) {
      case InspectionResult.reuse:
        return {
          'title': 'Apto para Reutilización',
          'description': 'Este panel cumple con los estándares de calidad y puede ser reutilizado en nuevas instalaciones.',
          'icon': Icons.check_circle_outline,
          'color': Colors.green,
        };
      case InspectionResult.recycle:
        return {
          'title': 'Enviar a Reciclaje',
          'description': 'Este panel no cumple con los estándares mínimos. Sus materiales serán reciclados responsablemente.',
          'icon': Icons.recycling,
          'color': Colors.orange,
        };
      case InspectionResult.art:
        return {
          'title': 'Candidato a Arte',
          'description': '¡Este panel tiene potencial artístico! Será enviado al programa de arte sustentable.',
          'icon': Icons.palette,
          'color': Colors.purple,
        };
      default:
        return {
          'title': 'Procesando',
          'description': 'Evaluando el panel...',
          'icon': Icons.hourglass_empty,
          'color': Colors.grey,
        };
    }
  }

  void _closeAndReturn() {
    // Volver a la pantalla de escaneo
    Navigator.of(context).popUntil(
      (route) => route.settings.name == '/inspector/scan' || route.isFirst,
    );
  }
}
```

---

## Paso 3: Registrar la Ruta

Modificar el archivo de rutas (probablemente `main.dart` o `app_routes.dart`):

```dart
import 'screens/inspector/inspection_feedback_screen.dart';

// En las rutas:
'/inspector/feedback': (context) => const InspectionFeedbackScreen(),
```

O si usas rutas con argumentos:

```dart
case '/inspector/feedback':
  final args = settings.arguments as Map<String, dynamic>?;
  return MaterialPageRoute(
    builder: (_) => InspectionFeedbackScreen(
      inspection: args?['inspection'] as Inspection?,
    ),
    settings: settings,
  );
```

---

## Paso 4: Modificar el Formulario para Navegar al Feedback

Modificar `lib/screens/inspector/inspection_form_screen.dart`:

Reemplazar el método `_submitInspection`:

```dart
Future<void> _submitInspection() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => _isSubmitting = true);

  final provider = context.read<InspectorProvider>();
  final success = await provider.performInspection(
    inspectorId: MockUsers.inspectorId,
    voltage: double.parse(_voltageController.text),
    amps: double.parse(_ampsController.text),
    condition: _selectedCondition,
    notes: _notesController.text.isNotEmpty ? _notesController.text : null,
  );

  setState(() => _isSubmitting = false);

  if (success && mounted) {
    // Navegar a pantalla de feedback en lugar de mostrar dialog
    Navigator.pushReplacementNamed(
      context,
      '/inspector/feedback',
      arguments: {
        'inspection': provider.lastInspection,
      },
    );
  } else if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.error ?? 'Error al enviar inspección'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
```

Y eliminar o comentar el método `_showResultDialog` ya que no se usará.

---

## Paso 5: Actualizar InspectorProvider para Cambiar Estado en Backend

Modificar `lib/providers/inspector_provider.dart`:

El método `performInspection` ya debería llamar al backend. Asegúrate de que el backend actualice tanto la BD como blockchain.

---

## Verificación

### Probar el flujo completo

1. Ejecutar la app: `flutter run`
2. Ir a Inspector > Escanear
3. Escanear un panel válido
4. Llenar el formulario de inspección
5. Presionar "Enviar Inspección"
6. Ver la animación de carga (2-4 segundos)
7. Ver el resultado aleatorio (Reuso/Reciclaje/Arte)
8. Presionar "Continuar Escaneando" para volver

### Casos de prueba

| Acción | Resultado Esperado |
|--------|-------------------|
| Enviar inspección | Navega a pantalla de feedback |
| Durante carga | Muestra mensajes rotativos |
| Después de carga | Muestra resultado con animación |
| Presionar "Continuar" | Vuelve a pantalla de escaneo |
| Presionar "Volver al Inicio" | Vuelve al home del inspector |

---

## Personalización

### Cambiar probabilidades de resultados

En `_simulateProcessing()`:

```dart
// Pesos actuales: 40% reuso, 40% reciclaje, 20% arte
final random = Random().nextDouble();
if (random < 0.4) {
  _result = InspectionResult.reuse;
} else if (random < 0.8) {
  _result = InspectionResult.recycle;
} else {
  _result = InspectionResult.art;
}
```

### Cambiar tiempo de procesamiento

```dart
// Actualmente: 2-4 segundos
final processingTime = 2000 + Random().nextInt(2000);
```

### Usar resultado real del backend

Cuando el backend devuelva el resultado real, reemplazar la lógica aleatoria:

```dart
// En lugar de generar aleatorio, usar:
_result = widget.inspection?.aiRecommendation ?? InspectionResult.pending;
```
