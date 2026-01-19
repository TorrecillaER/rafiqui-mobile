import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/inspector_provider.dart';
import '../../utils/app_theme.dart';
import '../../config/mock_users.dart';
import '../../models/inspection.dart';
import '../../widgets/modern_card.dart';
import 'inspection_feedback_screen.dart';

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
  File? _capturedPhoto;
  InspectionResult? _mockResult;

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
        body: Container(
          decoration: const BoxDecoration(gradient: AppGradients.dark),
          child: const Center(
            child: Text('No hay panel seleccionado', style: TextStyle(color: AppColors.textLight)),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.dark),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Info del panel
                      _buildPanelInfoCard(asset),
                      const SizedBox(height: 24),

                      // Mediciones
                      const Text(
                        'Mediciones Eléctricas',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textLight),
                      ),
                      const SizedBox(height: 12),
                      
                      Row(
                        children: [
                          Expanded(
                            child: _buildDarkTextField(
                              controller: _voltageController,
                              label: 'Voltaje (V)',
                              icon: Icons.electric_bolt,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                            child: _buildDarkTextField(
                              controller: _ampsController,
                              label: 'Amperaje (A)',
                              icon: Icons.speed,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                      const SizedBox(height: 24),

                      // Condición física
                      const Text(
                        'Condición Física',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textLight),
                      ),
                      const SizedBox(height: 12),
                      
                      _buildConditionSelector(),
                      const SizedBox(height: 24),

                      // Foto del panel
                      const Text(
                        'Foto del Panel',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textLight),
                      ),
                      const SizedBox(height: 12),
                      _buildPhotoSection(),
                      const SizedBox(height: 24),

                      // Notas
                      _buildDarkTextField(
                        controller: _notesController,
                        label: 'Notas (opcional)',
                        hint: 'Observaciones adicionales...',
                        icon: Icons.notes,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),

                      // Botones mock para resultado IA
                      _buildMockResultButtons(),
                      const SizedBox(height: 100),

                    ],
                  ),
                ),
              ),
              _buildBottomButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final provider = context.watch<InspectorProvider>();
    final asset = provider.currentAsset;
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: AppColors.textLight),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inspeccionar Panel',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                Text(
                  asset?.brand ?? 'Panel Solar',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.search, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundDark,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: GradientButton(
          text: _isSubmitting ? 'Enviando...' : 'Enviar Inspección',
          icon: Icons.send,
          onPressed: _isSubmitting ? null : _submitInspection,
        ),
      ),
    );
  }

  Widget _buildPanelInfoCard(dynamic asset) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.solar_power, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.brand ?? 'Panel Solar',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Modelo: ${asset.model ?? "Desconocido"}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight.withValues(alpha: 0.7),
                  ),
                ),
                if (asset.nfcTagId != null)
                  Text(
                    'NFC: ${asset.nfcTagId}',
                    style: TextStyle(
                      fontSize: 12,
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

  Widget _buildDarkTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.textLight),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.secondary),
        labelStyle: TextStyle(color: AppColors.textLight.withValues(alpha: 0.7)),
        hintStyle: TextStyle(color: AppColors.textLight.withValues(alpha: 0.5)),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.secondary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        errorStyle: const TextStyle(color: AppColors.error),
      ),
    );
  }

  Widget _buildConditionSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _conditions.map((condition) {
        final isSelected = _selectedCondition == condition['value'];
        return GestureDetector(
          onTap: () => setState(() => _selectedCondition = condition['value']),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected 
                  ? (condition['color'] as Color).withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? condition['color'] : Colors.white.withValues(alpha: 0.2),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  condition['icon'],
                  color: isSelected ? condition['color'] : AppColors.textLight.withValues(alpha: 0.7),
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  condition['label'],
                  style: TextStyle(
                    color: isSelected ? condition['color'] : AppColors.textLight,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPhotoSection() {
    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _capturedPhoto != null ? AppColors.primary : Colors.white.withValues(alpha: 0.1),
            width: _capturedPhoto != null ? 2 : 1,
          ),
        ),
        child: _capturedPhoto != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      _capturedPhoto!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _capturedPhoto = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Foto capturada',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, size: 48, color: AppColors.textLight.withValues(alpha: 0.5)),
                  const SizedBox(height: 8),
                  Text(
                    'Toca para tomar foto del panel',
                    style: TextStyle(color: AppColors.textLight.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Requerido para análisis de IA',
                    style: TextStyle(color: AppColors.textLight.withValues(alpha: 0.5), fontSize: 12),
                  ),
                ],
              ),
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: AppGradients.dark,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Seleccionar Foto',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.secondary),
                title: const Text('Cámara', style: TextStyle(color: AppColors.textLight)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.secondary),
                title: const Text('Galería', style: TextStyle(color: AppColors.textLight)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _capturedPhoto = File(pickedFile.path);
      });
    }
  }

  Widget _buildMockResultButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.science, color: Colors.amber),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'MODO DEMO: Selecciona el resultado de IA (esto desaparecerá cuando se integre la IA real)',
                  style: TextStyle(
                    color: Colors.amber.shade300,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Resultado Mock de IA',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textLight),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildMockResultOption(
                result: InspectionResult.reuse,
                label: 'Reuso',
                icon: Icons.recycling,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMockResultOption(
                result: InspectionResult.art,
                label: 'Arte',
                icon: Icons.palette,
                color: Colors.purple,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMockResultOption(
                result: InspectionResult.recycle,
                label: 'Reciclaje',
                icon: Icons.delete_outline,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        if (_mockResult == null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Selecciona un resultado para continuar',
              style: TextStyle(color: AppColors.textLight.withValues(alpha: 0.5), fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildMockResultOption({
    required InspectionResult result,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _mockResult == result;
    return GestureDetector(
      onTap: () => setState(() => _mockResult = result),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.white.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : AppColors.textLight.withValues(alpha: 0.5), size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : AppColors.textLight.withValues(alpha: 0.7),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitInspection() async {
    if (!_formKey.currentState!.validate()) return;

    // Validar que se haya seleccionado un resultado mock
    if (_mockResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un resultado de IA'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Validar que se haya tomado foto
    if (_capturedPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor toma una foto del panel'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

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
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => InspectionFeedbackScreen(
            inspection: provider.lastInspection,
            mockResult: _mockResult,
          ),
        ),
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

}
