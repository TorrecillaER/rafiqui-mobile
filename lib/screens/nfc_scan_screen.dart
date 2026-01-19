import 'package:flutter/material.dart';
import '../services/nfc_service.dart';
import '../models/nfc_tag_model.dart';

class NfcScanScreen extends StatefulWidget {
  const NfcScanScreen({super.key});

  @override
  State<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends State<NfcScanScreen> {
  final NfcService _nfcService = NfcService();
  
  bool _isScanning = false;
  bool _nfcAvailable = false;
  String? _lastTagId;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkNfcAvailability();
  }

  Future<void> _checkNfcAvailability() async {
    final available = await _nfcService.isNfcAvailable();
    setState(() {
      _nfcAvailable = available;
    });
  }

  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _errorMessage = null;
      _lastTagId = null;
    });

    // Si no hay NFC disponible, usar simulación directamente
    if (!_nfcAvailable) {
      await _nfcService.simulateNfcSession(onTagRead: _handleTagRead);
      return;
    }

    try {
      await _nfcService.startNfcSession(
        onTagRead: _handleTagRead,
        onError: (error) {
          // Si falla por permisos o error de sesión (común en iOS sin cuenta paga), usar simulación
          if (error.contains("Sandbox restriction") || error.contains("Session invalidated")) {
             _nfcService.simulateNfcSession(onTagRead: _handleTagRead);
          } else {
            setState(() {
              _errorMessage = error;
              _isScanning = false;
            });
          }
        },
      );
    } catch (e) {
       // Fallback general a simulación
       await _nfcService.simulateNfcSession(onTagRead: _handleTagRead);
    }
  }

  void _handleTagRead(String tagId) {
    setState(() {
      _lastTagId = tagId;
      _isScanning = false;
    });
    
    final tag = NfcTagModel(
      tagId: tagId,
      scannedAt: DateTime.now(),
    );
    
    _showSuccessDialog(tag);
  }

  Future<void> _stopScan() async {
    await _nfcService.stopNfcSession();
    setState(() {
      _isScanning = false;
    });
  }

  void _showSuccessDialog(NfcTagModel tag) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Tag Detectado'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID del Tag:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            SelectableText(
              tag.tagId,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Escaneado: ${tag.scannedAt.toString().substring(0, 19)}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Navegar a pantalla de vinculación con panel
            },
            child: const Text('Vincular Panel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear NFC'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono NFC animado
              Icon(
                Icons.nfc,
                size: 120,
                color: _isScanning ? Colors.green : Colors.grey[400],
              ),
              const SizedBox(height: 32),
              
              // Estado NFC
              if (!_nfcAvailable)
                const Card(
                  color: Colors.red,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'NFC no disponible',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // Mensaje de estado
              if (_nfcAvailable) ...[
                Text(
                  _isScanning
                      ? 'Acerca el dispositivo al tag NFC...'
                      : 'Presiona el botón para escanear',
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                
                // Botón de escaneo
                ElevatedButton.icon(
                  onPressed: _isScanning ? _stopScan : _startScan,
                  icon: Icon(_isScanning ? Icons.stop : Icons.nfc),
                  label: Text(_isScanning ? 'Detener' : 'Iniciar Escaneo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isScanning ? Colors.red : Colors.green[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                ),
              ],
              
              // Último tag leído
              if (_lastTagId != null) ...[
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Último Tag Leído:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          _lastTagId!,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              
              // Error
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nfcService.stopNfcSession();
    super.dispose();
  }
}
