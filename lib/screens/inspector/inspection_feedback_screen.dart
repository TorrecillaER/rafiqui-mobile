import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/inspection.dart';
import 'refurbishment_checklist_screen.dart';

class InspectionFeedbackScreen extends StatefulWidget {
  final Inspection? inspection;
  final InspectionResult? mockResult;
  
  const InspectionFeedbackScreen({
    super.key,
    this.inspection,
    this.mockResult,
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
  
  final List<String> _processingMessages = [
    'Analizando imagen del panel...',
    'Evaluando condición física con IA...',
    'Calculando eficiencia energética...',
    'Procesando mediciones eléctricas...',
    'Consultando modelo de IA...',
    'Calculando resultado por IA...',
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
    
    _startMessageRotation();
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
    // Simular tiempo de procesamiento para UX (1-2 segundos)
    final processingTime = 1000 + Random().nextInt(1000);
    await Future.delayed(Duration(milliseconds: processingTime));
    
    if (!mounted) return;
    
    // USAR EL RESULTADO MOCK SELECCIONADO POR EL USUARIO
    // Cuando se integre la IA real, esto usará widget.inspection.aiRecommendation
    if (widget.mockResult != null) {
      _result = widget.mockResult!;
    } else if (widget.inspection != null) {
      _result = widget.inspection!.aiRecommendation;
    } else {
      // Fallback solo si no hay inspección (no debería pasar)
      _result = InspectionResult.pending;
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
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    strokeWidth: 6,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary.withValues(alpha: 0.3),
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
            
            const Text(
              'Calculando resultado por IA',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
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
                        : AppColors.primary.withValues(alpha: 0.3),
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
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: resultData['color'].withValues(alpha: 0.1),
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
              
              Text(
                resultData['subtitle'],
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Próximos Pasos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      resultData['nextSteps'],
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              
              if (_result == InspectionResult.reuse && widget.inspection != null)
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => RefurbishmentChecklistScreen(
                                assetId: widget.inspection!.assetId,
                                assetQrCode: widget.inspection!.assetId,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Iniciar Reacondicionamiento',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Volver al Inicio',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _getResultData() {
    switch (_result) {
      case InspectionResult.reuse:
        return {
          'icon': Icons.recycling,
          'color': Colors.green,
          'title': 'Apto para Reuso',
          'subtitle': 'Este panel puede ser reutilizado',
          'nextSteps': 'El panel será limpiado, reparado si es necesario, y puesto a la venta para darle una segunda vida útil.',
        };
      case InspectionResult.recycle:
        return {
          'icon': Icons.delete_outline,
          'color': Colors.orange,
          'title': 'Enviar a Reciclaje',
          'subtitle': 'Este panel será reciclado',
          'nextSteps': 'El panel será enviado a una planta de reciclaje especializada donde sus materiales serán recuperados y reutilizados.',
        };
      case InspectionResult.art:
        return {
          'icon': Icons.palette,
          'color': Colors.purple,
          'title': 'Candidato a Arte',
          'subtitle': '¡Este panel tiene potencial artístico!',
          'nextSteps': 'El panel será evaluado por nuestro equipo de arte para crear una pieza única que será tokenizada como NFT.',
        };
      default:
        return {
          'icon': Icons.help_outline,
          'color': Colors.grey,
          'title': 'Pendiente',
          'subtitle': 'Resultado no disponible',
          'nextSteps': 'Por favor, contacta al administrador.',
        };
    }
  }
}
