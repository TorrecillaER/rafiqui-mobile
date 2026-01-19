import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../providers/inspector_provider.dart';
import '../../services/inspection_service.dart';
import 'refurbishment_checklist_screen.dart';
import 'art_publish_form_screen.dart';
import 'recycle_screen.dart';

class InspectorScanScreen extends StatefulWidget {
  const InspectorScanScreen({super.key});

  @override
  State<InspectorScanScreen> createState() => _InspectorScanScreenState();
}

class _InspectorScanScreenState extends State<InspectorScanScreen> {
  final String _userName = 'Raul'; // Mock user
  final String _currentShift = 'TURNO MAÑANA';
  bool _isScanning = false;
  MobileScannerController? _scannerController;
  bool _hasScanned = false;

  String get _currentDate {
    final months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.day}';
  }

  Future<void> _simulateNfcScan() async {
    setState(() => _isScanning = true);
    
    final provider = context.read<InspectorProvider>();
    
    // Simulate reading an NFC tag
    // For demo purposes, we pick a pending asset if available, or a random ID
    String nfcId;
    if (provider.pendingAssets.isNotEmpty) {
      nfcId = provider.pendingAssets.first.nfcTagId ?? 'NFC-UNKNOWN';
    } else {
      // Generar un ID que probablemente fallará si no hay assets, 
      // o podríamos usar uno conocido para testing si tuviéramos mocks.
      nfcId = 'NFC-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    }

    final success = await provider.findAssetByNfc(nfcId);
    
    if (!mounted) return;

    setState(() => _isScanning = false);

    if (success) {
      // Navigate to inspection form
      Navigator.pushNamed(context, '/inspector/inspect');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Panel no encontrado o no apto para inspección'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _startQrScan() {
    _hasScanned = false;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildQrScannerSheet(),
    );
  }

  Widget _buildQrScannerSheet() {
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade900,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                const Icon(Icons.qr_code_scanner, color: Colors.white),
                const SizedBox(width: 12),
                const Text(
                  'Escanear Código QR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    _scannerController?.dispose();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  controller: _scannerController,
                  onDetect: (capture) {
                    if (_hasScanned) return;
                    
                    final List<Barcode> barcodes = capture.barcodes;
                    if (barcodes.isEmpty) return;
                    
                    final String? code = barcodes.first.rawValue;
                    if (code == null || code.isEmpty) return;
                    
                    _hasScanned = true;
                    _scannerController?.dispose();
                    Navigator.pop(context);
                    _handleQrCode(code);
                  },
                ),
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primary,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Apunta al código QR del panel',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleQrCode(String qrCodeRaw) async {
    setState(() => _isScanning = true);
    
    String qrCodeValue;
    
    try {
      // Intentar parsear como JSON
      final jsonData = json.decode(qrCodeRaw);
      
      // Extraer el campo qrCode del JSON
      if (jsonData is Map<String, dynamic> && jsonData.containsKey('qrCode')) {
        qrCodeValue = jsonData['qrCode'] as String;
      } else {
        // Si no tiene el campo qrCode, usar el valor completo
        qrCodeValue = qrCodeRaw;
      }
    } catch (e) {
      // Si no es JSON válido, usar el valor tal cual
      qrCodeValue = qrCodeRaw;
    }
    
    final inspectionService = InspectionService();
    
    // Primero intentar buscar para arte
    print('🎨 Buscando panel candidato a arte: $qrCodeValue');
    final artCandidateResponse = await inspectionService.findArtCandidateByQrCode(qrCodeValue);
    print('🎨 Respuesta arte - Success: ${artCandidateResponse.success}, Error: ${artCandidateResponse.error}');
    
    if (!mounted) return;
    
    if (artCandidateResponse.success && artCandidateResponse.data != null) {
      // Panel candidato a arte
      print('✅ Panel es candidato a arte, navegando al formulario');
      setState(() => _isScanning = false);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ArtPublishFormScreen(
            assetId: artCandidateResponse.data!.id,
            assetQrCode: artCandidateResponse.data!.qrCode ?? artCandidateResponse.data!.id,
            assetBrand: artCandidateResponse.data!.brand,
            assetModel: artCandidateResponse.data!.model,
          ),
        ),
      );
      return;
    }
    print('❌ Panel NO es candidato a arte, continuando con otros flujos...');
    
    // Intentar buscar para reciclaje
    print('♻️ Buscando panel para reciclaje: $qrCodeValue');
    final recycleResponse = await inspectionService.findAssetForRecycle(qrCodeValue);
    print('♻️ Respuesta reciclaje - Success: ${recycleResponse.success}, Error: ${recycleResponse.error}');
    
    if (!mounted) return;
    
    if (recycleResponse.success && recycleResponse.data != null) {
      // Panel listo para reciclaje
      print('✅ Panel listo para reciclaje, navegando a pantalla de reciclaje');
      setState(() => _isScanning = false);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => RecycleScreen(
            assetId: recycleResponse.data!.asset!.id,
            assetQrCode: recycleResponse.data!.asset!.qrCode ?? recycleResponse.data!.asset!.id,
            assetBrand: recycleResponse.data!.asset!.brand,
            assetModel: recycleResponse.data!.asset!.model,
          ),
        ),
      );
      return;
    }
    print('❌ Panel NO es para reciclaje, continuando con otros flujos...');

    // Intentar buscar para reacondicionamiento
    final refurbishmentResponse = await inspectionService.findAssetForRefurbishment(qrCodeValue);
    
    if (!mounted) return;
    
    if (refurbishmentResponse.success && refurbishmentResponse.data != null) {
      // Panel listo para reacondicionamiento
      setState(() => _isScanning = false);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => RefurbishmentChecklistScreen(
            assetId: refurbishmentResponse.data!.id,
            assetQrCode: refurbishmentResponse.data!.qrCode ?? refurbishmentResponse.data!.id,
          ),
        ),
      );
      return;
    }
    
    // Si no está listo para reacondicionamiento, intentar para inspección
    final provider = context.read<InspectorProvider>();
    final success = await provider.findAssetByQrCode(qrCodeValue);
    
    if (!mounted) return;

    setState(() => _isScanning = false);

    if (success) {
      Navigator.pushNamed(context, '/inspector/inspect');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Panel no encontrado o no disponible'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  void _showManualEntryDialog() {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ingresar ID Manualmente'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Ej: NFC-1234',
            labelText: 'ID del Panel',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                Navigator.pop(dialogContext);
                setState(() => _isScanning = true);
                
                final provider = context.read<InspectorProvider>();
                final success = await provider.findAssetByNfc(controller.text);
                
                if (!mounted) return;

                setState(() => _isScanning = false);

                if (success) {
                  Navigator.pushNamed(context, '/inspector/inspect');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(provider.error ?? 'Error al buscar panel'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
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
            Expanded(
              child: _buildScanOptions(),
            ),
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
          Container(
            width: 100,
            height: 100,
            padding: const EdgeInsets.all(8),
            child: Image.network(
              'https://res.cloudinary.com/dszhbfyki/image/upload/v1768530966/logo-removebg-preview.png',
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.eco, color: AppColors.primary, size: 60);
              },
            ),
          ),
          const Spacer(),
          // Shift info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _currentShift,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              Text(
                _currentDate,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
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

  Widget _buildScanOptions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Context card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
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
                          color: AppColors.textLight.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Almacén General',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Área de Recepción',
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
                    color: AppColors.primary.withValues(alpha: 0.1),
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
              color: AppColors.secondary.withValues(alpha: 0.1),
            ),
            child: Center(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                  boxShadow: AppShadows.medium,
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
                      child: _isScanning 
                        ? const CircularProgressIndicator()
                        : const Icon(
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
            child: Text(
              _isScanning ? 'Buscando...' : 'Listo para escanear',
              style: const TextStyle(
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
              color: AppColors.textLight,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Mantén el dispositivo cerca de la etiqueta para identificar el panel e iniciar la inspección.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textLight.withValues(alpha: 0.8),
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
                  onPressed: _isScanning ? null : _simulateNfcScan,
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
                  onPressed: _isScanning ? null : _startQrScan,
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
            onPressed: _isScanning ? null : _showManualEntryDialog,
            icon: const Icon(Icons.keyboard),
            label: const Text('Ingresar ID Manualmente'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.secondary,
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
                color: AppColors.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
