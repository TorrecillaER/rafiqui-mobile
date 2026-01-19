import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController controller = MobileScannerController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear QR'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          // Botones de control (Flash y Cámara)
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, state, child) {
              final torchState = state.torchState;
              final cameraDirection = state.cameraDirection;
              
              return Row(
                children: [
                  IconButton(
                    icon: Icon(
                      torchState == TorchState.on ? Icons.flash_on : Icons.flash_off,
                      color: torchState == TorchState.on ? Colors.yellow : Colors.grey,
                    ),
                    onPressed: () => controller.toggleTorch(),
                  ),
                  IconButton(
                    icon: Icon(
                      cameraDirection == CameraFacing.front 
                          ? Icons.camera_front 
                          : Icons.camera_rear,
                    ),
                    onPressed: () => controller.switchCamera(),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: MobileScanner(
        controller: controller,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              // Evitar múltiples pops si detecta muy rápido
              controller.stop();
              if (mounted) {
                 Navigator.pop(context, barcode.rawValue);
              }
              break;
            }
          }
        },
      ),
    );
  }
}
