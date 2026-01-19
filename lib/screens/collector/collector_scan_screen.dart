import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../models/asset.dart';
import '../../models/collection_request.dart';
import '../../providers/collector_provider.dart';
import 'qr_scan_screen.dart';

class CollectorScanScreen extends StatefulWidget {
  const CollectorScanScreen({super.key});

  @override
  State<CollectorScanScreen> createState() => _CollectorScanScreenState();
}

class _CollectorScanScreenState extends State<CollectorScanScreen> {
  // Mock data - In a real app this would come from UserProvider
  final String _userName = 'Juan P.';
  
  Asset? _lastScannedAsset;
  bool _showSuccessBanner = false;

  void _simulateNfcScan() async {
    final provider = context.read<CollectorProvider>();
    
    // Simulate reading an NFC tag
    final nfcId = 'NFC-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    
    // Call provider to register scan
    // We're just simulating scanning a "Canadian Solar" panel for demo purposes
    final success = await provider.scanPanel(
      nfcId,
      brand: 'Canadian Solar',
      model: 'CS3W-450MS',
    );

    if (success && mounted) {
      final newAsset = provider.scannedAssets.last;
      
      setState(() {
        _lastScannedAsset = newAsset;
        _showSuccessBanner = true;
      });

      // Show success feedback screen
      _showScanSuccessScreen(newAsset);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Error al registrar panel'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _startQrScan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const QrScanScreen(),
      ),
    );
  }

  void _closeLot() async {
    final provider = context.read<CollectorProvider>();
    final success = await provider.completeCollection();
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recolección completada exitosamente'),
          backgroundColor: AppColors.success,
        ),
      );
      // Navigate back to home logic is handled by provider state change
    }
  }

  void _showScanSuccessScreen(Asset asset) {
    final activeRequest = context.read<CollectorProvider>().activeRequest;
    if (activeRequest == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScanSuccessScreen(
          asset: asset,
          lotId: activeRequest.id,
          onScanAnother: () {
            Navigator.pop(context);
          },
          onCloseLot: () {
            Navigator.pop(context);
            _closeLot();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CollectorProvider>(
      builder: (context, provider, child) {
        final activeRequest = provider.activeRequest;

        if (activeRequest == null) {
          return Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.dark,
              ),
              child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_late_outlined,
                    size: 64,
                    color: AppColors.textLight.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay recolección activa',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Selecciona una solicitud para comenzar',
                    style: TextStyle(
                      color: AppColors.textLight.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
              ),
            ),
          );
        }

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
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        _buildActiveLotCard(activeRequest.id, provider.scannedAssets.length),
                        if (_showSuccessBanner && _lastScannedAsset != null)
                          _buildSuccessBanner(activeRequest.id),
                        const SizedBox(height: 24),
                        _buildRecentActivity(provider.scannedAssets),
                        const SizedBox(height: 24),
                        _buildCompleteButton(provider, activeRequest),
                        const SizedBox(height: 100), // Space for bottom buttons
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ),
          ),
          bottomSheet: _buildScanButtons(),
        );
      },
    );
  }

  Widget _buildCompleteButton(CollectorProvider provider, CollectionRequest request) {
    final int currentCount = provider.scannedAssets.length;
    final int targetCount = request.estimatedCount;
    final bool isComplete = currentCount == targetCount;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
             if (isComplete) {
               _closeLot();
             } else {
               ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      currentCount < targetCount 
                        ? 'Faltan ${targetCount - currentCount} paneles para completar el lote.'
                        : 'Hay ${currentCount - targetCount} paneles extra. El conteo debe ser exacto.',
                    ),
                    backgroundColor: AppColors.warning,
                    duration: const Duration(seconds: 3),
                  ),
                );
             }
          },
          icon: const Icon(Icons.check_circle_outline),
          label: Text('FINALIZAR RECOLECCIÓN ($currentCount/$targetCount)'),
          style: ElevatedButton.styleFrom(
            backgroundColor: isComplete ? AppColors.success : Colors.grey.shade400,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
             shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: isComplete ? 2 : 0,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      //padding: const EdgeInsets.all(20),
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
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.secondary),
            onPressed: () {
              // Refresh action
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActiveLotCard(String lotId, int scannedCount) {
    // Shorten ID for display
    final displayId = lotId.length > 8 ? '...${lotId.substring(lotId.length - 8)}' : lotId;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LOTE ACTIVO',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textLight.withValues(alpha: 0.6),
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '#$displayId',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppGradients.warning,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: const Text(
                  'En Progreso',
                  style: TextStyle(
                    color: AppColors.textLight,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Scanned count card
          Container(
            padding: const EdgeInsets.all(20),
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
                        'Paneles Escaneados',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textLight.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$scannedCount',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.qr_code_2,
                    size: 40,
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

  Widget _buildSuccessBanner(String lotId) {
    if (_lastScannedAsset == null) return const SizedBox.shrink();
    
    // Shorten IDs
    final assetId = _lastScannedAsset!.nfcTagId ?? 'N/A';
    final lotDisplayId = lotId.length > 6 ? '...${lotId.substring(lotId.length - 6)}' : lotId;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '¡Escaneo Exitoso!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textLight.withValues(alpha: 0.8),
                    ),
                    children: [
                      const TextSpan(text: 'Panel '),
                      TextSpan(
                        text: assetId,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLight,
                        ),
                      ),
                      const TextSpan(text: ' vinculado al Lote '),
                      TextSpan(
                        text: '#$lotDisplayId',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _showSuccessBanner = false;
              });
            },
            icon: Icon(Icons.close, color: AppColors.textLight.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(List<Asset> assets) {
    // Show most recent first
    final recentAssets = assets.reversed.take(5).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Actividad Reciente',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              TextButton(
                onPressed: () {
                  // TODO: View all activity
                },
                child: const Text(
                  'Ver Todo',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (recentAssets.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No hay paneles escaneados aún',
                  style: TextStyle(
                    color: AppColors.textLight.withValues(alpha: 0.6),
                  ),
                ),
              ),
            )
          else
            ...recentAssets.map((asset) => _buildActivityItem(asset)),
        ],
      ),
    );
  }

  Widget _buildActivityItem(Asset asset) {
    // Basic formatting for time
    final timeStr = asset.createdAt != null 
        ? "${asset.createdAt!.hour}:${asset.createdAt!.minute.toString().padLeft(2, '0')}"
        : "N/A";
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.solar_power,
              color: AppColors.secondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.nfcTagId ?? asset.qrCode ?? 'Sin ID',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$timeStr • ${asset.brand ?? 'Desconocido'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          // Status
          Icon(
            Icons.check_circle,
            color: AppColors.secondary,
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildScanButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF102038).withValues(alpha: 0.95),
            const Color(0xFF102038),
          ],
        ),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // NFC Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _simulateNfcScan,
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
                // QR Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _startQrScan,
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
            const SizedBox(height: 8),
            Text(
              'Seleccione el método de registro del panel',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textLight.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Scan Success Screen
class ScanSuccessScreen extends StatelessWidget {
  final Asset asset;
  final String lotId;
  final VoidCallback onScanAnother;
  final VoidCallback onCloseLot;

  const ScanSuccessScreen({
    super.key,
    required this.asset,
    required this.lotId,
    required this.onScanAnother,
    required this.onCloseLot,
  });

  @override
  Widget build(BuildContext context) {
    // Shorten IDs
    final displayAssetId = asset.nfcTagId ?? 'N/A';
    final displayLotId = lotId.length > 8 ? '...${lotId.substring(lotId.length - 8)}' : lotId;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    // Success illustration
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.secondary.withValues(alpha: 0.1),
                      ),
                      child: Center(
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.secondary,
                              width: 4,
                            ),
                          ),
                          child: const Icon(
                            Icons.check,
                            size: 60,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Success text
                    const Text(
                      '¡Escaneo Exitoso!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Panel info
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textPrimary,
                        ),
                        children: [
                          const TextSpan(text: 'Panel  '),
                          WidgetSpan(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                displayAssetId,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textPrimary,
                        ),
                        children: [
                          const TextSpan(text: 'vinculado al Lote '),
                          TextSpan(
                            text: '#$displayLotId',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Panel details card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'DETALLE DEL PANEL',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.tune,
                                  color: AppColors.secondary,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            displayAssetId,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDetailItem(
                                  'MARCA',
                                  asset.brand ?? 'N/A',
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildDetailItem(
                                  'MODELO',
                                  asset.model ?? 'N/A',
                                  showDot: true,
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
            ),
            // Bottom buttons
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onScanAnother,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('ESCANEAR OTRO PANEL'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onCloseLot,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('COMPLETAR RECOLECCIÓN'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: BorderSide(color: Colors.grey.shade300),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            color: AppColors.textPrimary,
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.recycling,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Rafiki',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              Text(
                'RECOLECTOR',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              Text(
                'Juan P.',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.oxfordBlue,
              shape: BoxShape.circle,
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

  Widget _buildDetailItem(String label, String value, {bool showDot = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            if (showDot)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 8),
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
