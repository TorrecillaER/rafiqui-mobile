import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/refurbishment_checklist.dart';
import '../../widgets/modern_card.dart';
import '../../services/inspection_service.dart';

class RefurbishmentChecklistScreen extends StatefulWidget {
  final String assetId;
  final String assetQrCode;

  const RefurbishmentChecklistScreen({
    super.key,
    required this.assetId,
    required this.assetQrCode,
  });

  @override
  State<RefurbishmentChecklistScreen> createState() => _RefurbishmentChecklistScreenState();
}

class _RefurbishmentChecklistScreenState extends State<RefurbishmentChecklistScreen> {
  late RefurbishmentChecklist _checklist;
  int _expandedPhaseIndex = 0;
  bool _isSubmitting = false;
  
  final _powerController = TextEditingController();
  final _voltageController = TextEditingController();
  final _healthController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _heightController = TextEditingController();
  final _notesController = TextEditingController();
  
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _checklist = RefurbishmentChecklist.defaultChecklist();
  }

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

  void _toggleStep(int phaseIndex, int stepIndex) {
    setState(() {
      _checklist.phases[phaseIndex].steps[stepIndex].isCompleted = 
        !_checklist.phases[phaseIndex].steps[stepIndex].isCompleted;
    });
  }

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

    _showTechnicalDataForm();
  }

  void _showTechnicalDataForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (context) => _buildTechnicalDataSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.dark,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildProgressBar(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _checklist.phases.length,
                  itemBuilder: (context, index) {
                    return _buildPhaseCard(_checklist.phases[index], index);
                  },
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
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textLight),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reacondicionamiento',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                Text(
                  'Panel ${widget.assetQrCode}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = _checklist.progressPercentage;
    final completedSteps = _checklist.completedStepsCount;
    final totalSteps = _checklist.totalStepsCount;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ModernCard(
        glassmorphism: true,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Progreso Total',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textLight,
                    ),
                  ),
                  Text(
                    '$completedSteps / $totalSteps pasos',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(progress * 100).toStringAsFixed(0)}% completado',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseCard(RefurbishmentPhase phase, int phaseIndex) {
    final isExpanded = _expandedPhaseIndex == phaseIndex;
    final isComplete = phase.isComplete;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ModernCard(
        glassmorphism: true,
        child: Column(
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _expandedPhaseIndex = isExpanded ? -1 : phaseIndex;
                });
              },
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: isComplete ? AppGradients.success : AppGradients.primary,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isComplete ? AppShadows.primaryGlow : null,
                      ),
                      child: Center(
                        child: Text(
                          phase.icon,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            phase.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '${phase.completedStepsCount}/${phase.steps.length} pasos',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textLight.withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (isComplete)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    gradient: AppGradients.success,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Completo',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.textLight,
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: phase.steps.asMap().entries.map((entry) {
                    final stepIndex = entry.key;
                    final step = entry.value;
                    return _buildStepItem(step, phaseIndex, stepIndex);
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(RefurbishmentStep step, int phaseIndex, int stepIndex) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: step.isCompleted 
              ? AppColors.success 
              : Colors.white.withValues(alpha: 0.1),
            width: step.isCompleted ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: () => _toggleStep(phaseIndex, stepIndex),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: step.isCompleted ? AppGradients.success : null,
                    border: step.isCompleted ? null : Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: step.isCompleted
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            step.icon,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              step.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textLight,
                                decoration: step.isCompleted 
                                  ? TextDecoration.lineThrough 
                                  : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        step.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textLight.withValues(alpha: 0.7),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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
          text: _checklist.isComplete 
            ? 'Finalizar Reacondicionamiento' 
            : 'Completar todos los pasos',
          icon: _checklist.isComplete ? Icons.check_circle : Icons.pending_actions,
          gradient: _checklist.isComplete ? AppGradients.success : AppGradients.primary,
          onPressed: _completeRefurbishment,
        ),
      ),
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
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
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
                          'Ingresa las mediciones del panel',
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
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('⚡ Potencia y Voltaje'),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _powerController,
                      label: 'Potencia Medida (W)',
                      hint: 'Ej: 350',
                      icon: Icons.bolt,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _voltageController,
                      label: 'Voltaje Medido (V)',
                      hint: 'Ej: 48.5',
                      icon: Icons.electric_bolt,
                      keyboardType: TextInputType.number,
                    ),
                    
                    const SizedBox(height: 24),
                    _buildSectionTitle('💚 Estado de Salud'),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _healthController,
                      label: 'Porcentaje de Salud (%)',
                      hint: 'Ej: 85',
                      icon: Icons.health_and_safety,
                      keyboardType: TextInputType.number,
                    ),
                    
                    const SizedBox(height: 24),
                    _buildSectionTitle('📏 Dimensiones (cm)'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _lengthController,
                            label: 'Largo',
                            hint: '165',
                            icon: Icons.straighten,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _widthController,
                            label: 'Ancho',
                            hint: '100',
                            icon: Icons.straighten,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _heightController,
                      label: 'Altura',
                      hint: '3.5',
                      icon: Icons.height,
                      keyboardType: TextInputType.number,
                    ),
                    
                    const SizedBox(height: 24),
                    _buildSectionTitle('📝 Notas Adicionales'),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _notesController,
                      label: 'Observaciones',
                      hint: 'Detalles adicionales del reacondicionamiento...',
                      icon: Icons.note,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            
            Container(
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
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textLight,
                          side: BorderSide(color: AppColors.textLight.withValues(alpha: 0.3)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        text: _isSubmitting ? 'Enviando...' : 'Completar',
                        icon: Icons.check_circle,
                        gradient: AppGradients.success,
                        onPressed: _isSubmitting ? null : _submitRefurbishment,
                      ),
                    ),
                  ],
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
        color: AppColors.textLight,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.textLight),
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
      ),
    );
  }

  Future<void> _submitRefurbishment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    final inspectionService = InspectionService();
    
    final response = await inspectionService.completeRefurbishment(
      assetId: widget.assetId,
      measuredPowerWatts: _powerController.text.isNotEmpty 
        ? double.tryParse(_powerController.text) 
        : null,
      measuredVoltage: _voltageController.text.isNotEmpty 
        ? double.tryParse(_voltageController.text) 
        : null,
      healthPercentage: _healthController.text.isNotEmpty 
        ? double.tryParse(_healthController.text) 
        : null,
      dimensionLength: _lengthController.text.isNotEmpty 
        ? double.tryParse(_lengthController.text) 
        : null,
      dimensionWidth: _widthController.text.isNotEmpty 
        ? double.tryParse(_widthController.text) 
        : null,
      dimensionHeight: _heightController.text.isNotEmpty 
        ? double.tryParse(_heightController.text) 
        : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (response.success) {
      Navigator.of(context).pop();
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.backgroundDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 32),
              SizedBox(width: 12),
              Text(
                '¡Completado!',
                style: TextStyle(color: AppColors.textLight),
              ),
            ],
          ),
          content: const Text(
            'El panel ha sido reacondicionado exitosamente y está listo para ser listado en venta.',
            style: TextStyle(color: AppColors.textLight),
          ),
          actions: [
            GradientButton(
              text: 'Finalizar',
              icon: Icons.home,
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error ?? 'Error al completar reacondicionamiento'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
