---
description: Agregar formulario de datos técnicos al completar reacondicionamiento y conectar con backend
---

# Step 19: Formulario de Datos Técnicos en Reacondicionamiento

Este workflow modifica la pantalla de checklist de reacondicionamiento para:
1. Mostrar un formulario de datos técnicos al completar todos los pasos
2. Capturar: Potencia, Voltaje, % Estado de Salud, Dimensiones
3. Enviar los datos al backend para cambiar estado a `LISTED_FOR_SALE`

## Prerrequisitos

- [ ] Pantalla de checklist existente (`refurbishment_checklist_screen.dart`)
- [ ] InspectionService con método para completar reacondicionamiento
- [ ] Backend con endpoint `POST /assets/:id/complete-refurbishment` actualizado

---

## Paso 1: Agregar Método en InspectionService

Modificar `lib/services/inspection_service.dart`, agregar al final:

```dart
/// Completar reacondicionamiento con datos técnicos
/// Cambia el estado del asset a LISTED_FOR_SALE
Future<ApiResponse<bool>> completeRefurbishment({
  required String assetId,
  String? notes,
  double? measuredPowerWatts,
  double? measuredVoltage,
  double? healthPercentage,
  double? dimensionLength,
  double? dimensionWidth,
  double? dimensionHeight,
  String? technicianId,
}) async {
  try {
    final data = <String, dynamic>{};
    
    if (notes != null) data['notes'] = notes;
    if (measuredPowerWatts != null) data['measuredPowerWatts'] = measuredPowerWatts;
    if (measuredVoltage != null) data['measuredVoltage'] = measuredVoltage;
    if (healthPercentage != null) {
      data['healthPercentage'] = healthPercentage;
      data['capacityRetainedPercent'] = healthPercentage; // Ambos campos
    }
    if (dimensionLength != null) data['dimensionLength'] = dimensionLength;
    if (dimensionWidth != null) data['dimensionWidth'] = dimensionWidth;
    if (dimensionHeight != null) data['dimensionHeight'] = dimensionHeight;
    if (technicianId != null) data['technicianId'] = technicianId;
    
    final response = await client.post(
      '/assets/$assetId/complete-refurbishment',
      data: data,
    );
    
    final result = response.data as Map<String, dynamic>;
    
    if (result['success'] == true) {
      return ApiResponse.success(true);
    } else {
      return ApiResponse.error(result['message'] ?? 'Error al completar reacondicionamiento');
    }
  } catch (e) {
    return ApiResponse.error('Error al completar reacondicionamiento: ${e.toString()}');
  }
}
```

---

## Paso 2: Crear Modelo para Datos Técnicos

Crear archivo `lib/models/refurbishment_data.dart`:

```dart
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
```

---

## Paso 3: Modificar Pantalla de Checklist

Reemplazar el contenido de `lib/screens/inspector/refurbishment_checklist_screen.dart`:

### 3.1 Agregar imports y variables de estado

Al inicio del archivo, después de los imports existentes:

```dart
import '../../services/inspection_service.dart';
import '../../config/mock_users.dart';
```

En la clase `_RefurbishmentChecklistScreenState`, agregar:

```dart
class _RefurbishmentChecklistScreenState extends State<RefurbishmentChecklistScreen> {
  late RefurbishmentChecklist _checklist;
  int _expandedPhaseIndex = 0;
  bool _isSubmitting = false;
  
  // Controllers para el formulario de datos técnicos
  final _powerController = TextEditingController();
  final _voltageController = TextEditingController();
  final _healthController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _heightController = TextEditingController();
  final _notesController = TextEditingController();
  
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _powerController.dispose();
    _voltageController.dispose();
    _healthController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _notesController.dispose();
    super.dispose();
  }
  
  // ... resto del código
}
```

### 3.2 Reemplazar método `_completeRefurbishment`

```dart
void _completeRefurbishment() {
  if (!_checklist.isComplete) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Debes completar todos los pasos antes de finalizar'),
        backgroundColor: AppColors.error,
      ),
    );
    return;
  }

  // Mostrar formulario de datos técnicos
  _showTechnicalDataForm();
}

void _showTechnicalDataForm() {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _buildTechnicalDataSheet(),
  );
}

Widget _buildTechnicalDataSheet() {
  return Container(
    height: MediaQuery.of(context).size.height * 0.85,
    decoration: BoxDecoration(
      gradient: AppGradients.dark,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    ),
    child: Form(
      key: _formKey,
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: AppGradients.success,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.assignment_turned_in, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Datos Técnicos Finales',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textLight,
                        ),
                      ),
                      Text(
                        'Ingresa las mediciones del panel reacondicionado',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Form fields
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sección: Potencia y Voltaje
                  _buildSectionTitle('⚡ Potencia y Voltaje'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _powerController,
                          label: 'Potencia (W)',
                          hint: 'Ej: 285',
                          icon: Icons.bolt,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Requerido';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Número inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _voltageController,
                          label: 'Voltaje (V)',
                          hint: 'Ej: 38.5',
                          icon: Icons.electric_meter,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Requerido';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Número inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Sección: Estado de Salud
                  _buildSectionTitle('💚 Estado de Salud'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _healthController,
                    label: 'Estado de Salud (%)',
                    hint: 'Ej: 92',
                    icon: Icons.health_and_safety,
                    keyboardType: TextInputType.number,
                    suffixText: '%',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      final num = double.tryParse(value);
                      if (num == null || num < 0 || num > 100) {
                        return 'Debe ser entre 0 y 100';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Sección: Dimensiones
                  _buildSectionTitle('📐 Dimensiones'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _lengthController,
                          label: 'Largo (cm)',
                          hint: 'Ej: 165',
                          icon: Icons.straighten,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Requerido';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _widthController,
                          label: 'Ancho (cm)',
                          hint: 'Ej: 99',
                          icon: Icons.straighten,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Requerido';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _heightController,
                    label: 'Grosor (cm)',
                    hint: 'Ej: 3.5',
                    icon: Icons.height,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Inválido';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Sección: Notas
                  _buildSectionTitle('📝 Notas (Opcional)'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _notesController,
                    label: 'Observaciones',
                    hint: 'Ej: Conectores MC4 reemplazados, backsheet sellado...',
                    icon: Icons.notes,
                    maxLines: 3,
                  ),
                  
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          
          // Submit button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.backgroundDark,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: GradientButton(
                text: _isSubmitting ? 'Guardando...' : 'Guardar y Listar para Venta',
                icon: _isSubmitting ? Icons.hourglass_empty : Icons.check_circle,
                gradient: AppGradients.success,
                onPressed: _isSubmitting ? () {} : _submitRefurbishment,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildSectionTitle(String title) {
  return Text(
    title,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: AppColors.secondary,
    ),
  );
}

Widget _buildTextField({
  required TextEditingController controller,
  required String label,
  required String hint,
  required IconData icon,
  TextInputType keyboardType = TextInputType.text,
  String? suffixText,
  int maxLines = 1,
  String? Function(String?)? validator,
}) {
  return TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    validator: validator,
    style: const TextStyle(color: AppColors.textLight),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffixText,
      labelStyle: TextStyle(color: AppColors.textLight.withOpacity(0.7)),
      hintStyle: TextStyle(color: AppColors.textLight.withOpacity(0.4)),
      prefixIcon: Icon(icon, color: AppColors.secondary),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.secondary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    ),
  );
}

Future<void> _submitRefurbishment() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  setState(() => _isSubmitting = true);
  
  // Cerrar el bottom sheet primero para mostrar loading en la pantalla principal
  Navigator.of(context).pop();

  final service = InspectionService();
  
  final response = await service.completeRefurbishment(
    assetId: widget.assetId,
    measuredPowerWatts: double.tryParse(_powerController.text),
    measuredVoltage: double.tryParse(_voltageController.text),
    healthPercentage: double.tryParse(_healthController.text),
    dimensionLength: double.tryParse(_lengthController.text),
    dimensionWidth: double.tryParse(_widthController.text),
    dimensionHeight: double.tryParse(_heightController.text),
    notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    technicianId: MockUsers.inspectorId, // Usar el ID del usuario actual
  );

  if (!mounted) return;
  
  setState(() => _isSubmitting = false);

  if (response.success) {
    _showSuccessDialog();
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response.error ?? 'Error al completar reacondicionamiento'),
        backgroundColor: AppColors.error,
      ),
    );
  }
}

void _showSuccessDialog() {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.backgroundDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppGradients.success,
              shape: BoxShape.circle,
              boxShadow: AppShadows.primaryGlow,
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            '¡Panel Listo!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'El panel ha sido reacondicionado y está disponible para venta en el marketplace.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textLight.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.link, size: 16, color: AppColors.secondary),
                SizedBox(width: 8),
                Text(
                  'Registrado en Blockchain',
                  style: TextStyle(
                    color: AppColors.secondary,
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
          child: GradientButton(
            text: 'Continuar',
            icon: Icons.arrow_forward,
            gradient: AppGradients.success,
            onPressed: () {
              Navigator.of(context).pop(); // Cerrar dialog
              Navigator.of(context).pop(); // Volver a pantalla anterior
            },
          ),
        ),
      ],
    ),
  );
}
```

---

## Paso 4: Agregar Estado `readyForReuse` al Modelo Asset (si no existe)

Verificar que `lib/models/asset.dart` tenga el estado:

```dart
enum AssetStatus {
  collected,
  warehouseReceived,
  inspecting,
  inspected,
  readyForReuse,      // ← Verificar que existe
  refurbishing,       // ← Verificar que existe
  listedForSale,      // ← Verificar que existe
  reused,
  recycled,
  artCandidate,
  artMinted,
}
```

Y en `_parseStatus`:

```dart
case 'READY_FOR_REUSE':
  return AssetStatus.readyForReuse;
case 'REFURBISHING':
  return AssetStatus.refurbishing;
case 'LISTED_FOR_SALE':
  return AssetStatus.listedForSale;
```

---

## Verificación

### Probar el flujo completo

1. Ejecutar la app: `flutter run`
2. Escanear un panel con estado `READY_FOR_REUSE`
3. Completar todos los pasos del checklist (11 pasos)
4. Presionar "Finalizar Reacondicionamiento"
5. Llenar el formulario de datos técnicos:
   - Potencia: 285 W
   - Voltaje: 38.5 V
   - Estado de Salud: 92%
   - Dimensiones: 165 x 99 x 3.5 cm
6. Presionar "Guardar y Listar para Venta"
7. Verificar el diálogo de éxito
8. Verificar en MongoDB que el asset tenga:
   - `status: "LISTED_FOR_SALE"`
   - `measuredPowerWatts: 285`
   - `measuredVoltage: 38.5`
   - `healthPercentage: 92`
   - `dimensionLength: 165`
   - `dimensionWidth: 99`
   - `dimensionHeight: 3.5`

### Casos de prueba

| Campo | Valor Inválido | Resultado Esperado |
|-------|----------------|-------------------|
| Potencia | "abc" | Error: "Número inválido" |
| Salud | "150" | Error: "Debe ser entre 0 y 100" |
| Voltaje | vacío | Error: "Requerido" |

---

## Resumen de Cambios

| Archivo | Cambio |
|---------|--------|
| `services/inspection_service.dart` | Agregar método `completeRefurbishment` |
| `models/refurbishment_data.dart` | Crear modelo (opcional) |
| `screens/inspector/refurbishment_checklist_screen.dart` | Agregar formulario de datos técnicos y conexión con backend |
| `models/asset.dart` | Verificar estados `readyForReuse`, `refurbishing`, `listedForSale` |
