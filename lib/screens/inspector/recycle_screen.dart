import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../services/inspection_service.dart';

class RecycleScreen extends StatefulWidget {
  final String assetId;
  final String assetQrCode;
  final String? assetBrand;
  final String? assetModel;

  const RecycleScreen({
    super.key,
    required this.assetId,
    required this.assetQrCode,
    this.assetBrand,
    this.assetModel,
  });

  @override
  State<RecycleScreen> createState() => _RecycleScreenState();
}

class _RecycleScreenState extends State<RecycleScreen> {
  bool _isProcessing = false;
  bool _isCompleted = false;
  Map<String, dynamic>? _recycleResult;
  final double _panelWeightKg = 20.0;

  Future<void> _processRecycle() async {
    setState(() => _isProcessing = true);

    final service = InspectionService();
    final response = await service.processRecycle(
      assetId: widget.assetId,
      operatorId: 'inspector-001', // TODO: Get from auth
      panelWeightKg: _panelWeightKg,
    );

    if (!mounted) return;

    setState(() => _isProcessing = false);

    if (response.success && response.data != null) {
      setState(() {
        _isCompleted = true;
        _recycleResult = response.data;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error ?? 'Error al procesar reciclaje'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Reciclar Panel'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SafeArea(
        child: _isCompleted ? _buildSuccessView() : _buildConfirmView(),
      ),
    );
  }

  Widget _buildConfirmView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Panel info card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppShadows.small,
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Icon(
                    Icons.recycling,
                    size: 40,
                    color: Colors.orange.shade700,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Panel Listo para Reciclar',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.assetQrCode,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 16),
                _buildInfoRow('Marca', widget.assetBrand ?? 'Desconocida'),
                _buildInfoRow('Modelo', widget.assetModel ?? 'Desconocido'),
                _buildInfoRow('Peso estimado', '${_panelWeightKg.toStringAsFixed(1)} kg'),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Materials breakdown
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppShadows.small,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Materiales a Recuperar',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildMaterialRow(
                  'Aluminio',
                  (_panelWeightKg * 0.35).toStringAsFixed(1),
                  Colors.grey.shade400,
                  Icons.view_in_ar,
                ),
                _buildMaterialRow(
                  'Vidrio',
                  (_panelWeightKg * 0.40).toStringAsFixed(1),
                  Colors.blue.shade200,
                  Icons.window,
                ),
                _buildMaterialRow(
                  'Silicio',
                  (_panelWeightKg * 0.15).toStringAsFixed(1),
                  Colors.purple.shade300,
                  Icons.memory,
                ),
                _buildMaterialRow(
                  'Cobre',
                  (_panelWeightKg * 0.10).toStringAsFixed(1),
                  Colors.orange.shade400,
                  Icons.cable,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Warning
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.amber.shade700),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Esta acción es irreversible. El panel será marcado como reciclado.',
                    style: TextStyle(
                      color: Colors.amber.shade900,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Confirm button
          Container(
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(100),
              boxShadow: AppShadows.medium,
            ),
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _processRecycle,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              child: _isProcessing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'CONFIRMAR RECICLAJE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Cancel button
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    final materials = _recycleResult?['recycleRecord']?['materials'] as Map<String, dynamic>?;
    final tokensMinted = _recycleResult?['recycleRecord']?['tokensMinted'] as Map<String, dynamic>?;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Success icon
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppShadows.small,
            ),
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: AppGradients.success,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '¡Reciclaje Completado!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Los materiales han sido separados y los tokens ERC-1155 minteados.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Materials recovered
          if (materials != null)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppShadows.small,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Materiales Recuperados',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildResultMaterialRow(
                    'Aluminio',
                    '${(materials['aluminum'] as num?)?.toStringAsFixed(1) ?? '0'} kg',
                    '${tokensMinted?['aluminum'] ?? 0} tokens',
                    Colors.grey.shade400,
                  ),
                  _buildResultMaterialRow(
                    'Vidrio',
                    '${(materials['glass'] as num?)?.toStringAsFixed(1) ?? '0'} kg',
                    '${tokensMinted?['glass'] ?? 0} tokens',
                    Colors.blue.shade200,
                  ),
                  _buildResultMaterialRow(
                    'Silicio',
                    '${(materials['silicon'] as num?)?.toStringAsFixed(1) ?? '0'} kg',
                    '${tokensMinted?['silicon'] ?? 0} tokens',
                    Colors.purple.shade300,
                  ),
                  _buildResultMaterialRow(
                    'Cobre',
                    '${(materials['copper'] as num?)?.toStringAsFixed(1) ?? '0'} kg',
                    '${tokensMinted?['copper'] ?? 0} tokens',
                    Colors.orange.shade400,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 32),

          // Done button
          Container(
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(100),
              boxShadow: AppShadows.medium,
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              child: const Text(
                'VOLVER AL INICIO',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialRow(String name, String kg, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            '$kg kg',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultMaterialRow(String name, String kg, String tokens, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  tokens,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            kg,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
