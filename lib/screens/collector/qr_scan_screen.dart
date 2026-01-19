import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../models/qr_panel_data.dart';
import '../../providers/collector_provider.dart';
import '../../utils/app_theme.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  
  bool _isProcessing = false;
  String? _lastScannedCode;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    
    final String? rawValue = barcodes.first.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;
    
    // Evitar procesar el mismo código consecutivamente muy rápido
    if (rawValue == _lastScannedCode) return;
    
    // Intentar parsear el JSON
    final qrData = QrPanelData.tryParse(rawValue);
    if (qrData == null) {
      _showError('Código QR inválido. Formato esperado: JSON con {qrCode, brand, model}');
      return;
    }

    setState(() {
      _isProcessing = true;
      _lastScannedCode = rawValue;
    });

    try {
      final provider = context.read<CollectorProvider>();
      final success = await provider.scanPanelQr(qrData);
      
      if (mounted) {
        if (success) {
          _showSuccess('Panel ${qrData.qrCode} registrado');
          // Pausa breve para feedback visual
          await Future.delayed(const Duration(seconds: 1));
          
          // Verificar si ya se alcanzó el número de paneles esperados
          if (mounted) {
            final request = provider.activeRequest;
            if (request != null && provider.scannedAssets.length >= request.estimatedCount) {
              _showAllPanelsScanned();
            }
          }
        } else {
          _showError(provider.error ?? 'Error al registrar panel');
        }
      }
    } catch (e) {
      if (mounted) _showError('Error inesperado: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  void _showAllPanelsScanned() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 12),
            Text('¡Completado!'),
          ],
        ),
        content: const Text(
          'Has escaneado todos los paneles de esta recolección. Puedes volver a la lista para completar la recolección.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar dialog
              Navigator.pop(context); // Cerrar escáner
            },
            child: const Text('Volver a Lista'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollectorProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear Panel QR'),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, state, child) {
                return Icon(
                  state.torchState == TorchState.on 
                      ? Icons.flash_on 
                      : Icons.flash_off,
                );
              },
            ),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Info de recolección activa
          _buildActiveRequestInfo(provider),
          
          // Contador de paneles escaneados
          _buildScannedCounter(provider),
          
          // Escáner QR
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                ),
                _buildScanOverlay(),
                if (_isProcessing) _buildProcessingOverlay(),
              ],
            ),
          ),
          
          // Botón para finalizar
          _buildBottomActions(context),
        ],
      ),
    );
  }

  Widget _buildActiveRequestInfo(CollectorProvider provider) {
    final request = provider.activeRequest;
    if (request == null) return const SizedBox.shrink();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: AppColors.primary.withValues(alpha: 0.1),
      child: Row(
        children: [
          const Icon(Icons.location_on, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              request.fullAddress,
              style: const TextStyle(fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannedCounter(CollectorProvider provider) {
    final request = provider.activeRequest;
    final scanned = provider.scannedAssets.length;
    final expected = request?.estimatedCount ?? 0;
    final isComplete = expected > 0 && scanned >= expected;
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isComplete ? Icons.check_circle : Icons.qr_code_2,
            color: isComplete ? Colors.green : AppColors.primary,
          ),
          const SizedBox(width: 8),
          Text(
            expected > 0 
                ? 'Paneles escaneados: $scanned / $expected'
                : 'Paneles escaneados: $scanned',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isComplete ? Colors.green : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanOverlay() {
    return Container(
      decoration: ShapeDecoration(
        shape: QrScannerOverlayShape(
          borderColor: AppColors.primary,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 10,
          cutOutSize: 300,
        ),
      ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.grey.shade800,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
              ),
            ),
            child: const Text('Volver a Lista'),
          ),
        ),
      ),
    );
  }
}

// Custom Painter para el overlay del scanner (similar a qr_code_scanner pero manual)
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderRadius;
  final double borderLength;
  final double borderWidth;
  final double cutOutSize;

  const QrScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderRadius = 0,
    this.borderLength = 40,
    this.borderWidth = 10,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero)
      ..addRect(_getCutOutRect(rect));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final width = rect.width;
    final height = rect.height;
    final cutOutRect = _getCutOutRect(rect);

    final backgroundPaint = Paint()
      ..color = const Color.fromRGBO(0, 0, 0, 0.5)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    // Draw background with cutout
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect)
        ..addRect(cutOutRect),
      backgroundPaint,
    );

    // Draw corners
    final cutOutLeft = cutOutRect.left;
    final cutOutTop = cutOutRect.top;
    final cutOutRight = cutOutRect.right;
    final cutOutBottom = cutOutRect.bottom;

    // Top left
    canvas.drawPath(
      Path()
        ..moveTo(cutOutLeft, cutOutTop + borderLength)
        ..lineTo(cutOutLeft, cutOutTop + borderRadius)
        ..quadraticBezierTo(cutOutLeft, cutOutTop, cutOutLeft + borderRadius, cutOutTop)
        ..lineTo(cutOutLeft + borderLength, cutOutTop),
      borderPaint,
    );

    // Top right
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRight - borderLength, cutOutTop)
        ..lineTo(cutOutRight - borderRadius, cutOutTop)
        ..quadraticBezierTo(cutOutRight, cutOutTop, cutOutRight, cutOutTop + borderRadius)
        ..lineTo(cutOutRight, cutOutTop + borderLength),
      borderPaint,
    );

    // Bottom right
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRight, cutOutBottom - borderLength)
        ..lineTo(cutOutRight, cutOutBottom - borderRadius)
        ..quadraticBezierTo(cutOutRight, cutOutBottom, cutOutRight - borderRadius, cutOutBottom)
        ..lineTo(cutOutRight - borderLength, cutOutBottom),
      borderPaint,
    );

    // Bottom left
    canvas.drawPath(
      Path()
        ..moveTo(cutOutLeft + borderLength, cutOutBottom)
        ..lineTo(cutOutLeft + borderRadius, cutOutBottom)
        ..quadraticBezierTo(cutOutLeft, cutOutBottom, cutOutLeft, cutOutBottom - borderRadius)
        ..lineTo(cutOutLeft, cutOutBottom - borderLength),
      borderPaint,
    );
  }

  Rect _getCutOutRect(Rect rect) {
    return Rect.fromCenter(
      center: rect.center,
      width: cutOutSize,
      height: cutOutSize,
    );
  }

  @override
  ShapeBorder scale(double t) {
    return QrScannerOverlayShape(
      borderColor: borderColor,
      borderRadius: borderRadius,
      borderLength: borderLength,
      borderWidth: borderWidth,
      cutOutSize: cutOutSize,
    );
  }
}
