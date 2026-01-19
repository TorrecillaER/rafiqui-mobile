import 'dart:typed_data';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/platform_tags.dart';

class NfcService {
  /// Verifica si el dispositivo soporta NFC
  Future<bool> isNfcAvailable() async {
    return await NfcManager.instance.isAvailable();
  }

  /// Inicia sesión de lectura NFC
  /// Retorna el ID del tag como String hexadecimal
  Future<String?> startNfcSession({
    required Function(String tagId) onTagRead,
    required Function(String error) onError,
  }) async {
    try {
      final isAvailable = await isNfcAvailable();
      if (!isAvailable) {
        onError('NFC no disponible en este dispositivo');
        return null;
      }

      NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            final tagId = _extractTagId(tag);
            if (tagId != null) {
              onTagRead(tagId);
            } else {
              onError('No se pudo leer el ID del tag');
            }
            await NfcManager.instance.stopSession();
          } catch (e) {
            onError('Error al procesar tag: $e');
            await NfcManager.instance.stopSession(errorMessage: e.toString());
          }
        },
        onError: (error) async {
          onError('Error NFC: ${error.message}');
        },
      );

      return null;
    } catch (e) {
      onError('Error iniciando sesión NFC: $e');
      return null;
    }
  }

  /// Detiene la sesión NFC activa
  Future<void> stopNfcSession() async {
    await NfcManager.instance.stopSession();
  }

  /// Simula una lectura de NFC para desarrollo (bypass restricción iOS Free Tier o falta de hardware)
  Future<void> simulateNfcSession({
    required Function(String tagId) onTagRead,
  }) async {
    await Future.delayed(const Duration(seconds: 2)); // Simular tiempo de escaneo
    
    // Generar un ID aleatorio simulado estilo hexadecimal
    // Usamos una semilla fija o aleatoria simple para demo
    final mockId = "04:1A:2B:3C:4D:5E:6F"; 
    
    onTagRead(mockId);
  }

  /// Extrae el ID único del tag en formato hexadecimal
  String? _extractTagId(NfcTag tag) {
    // Intentar obtener ID de diferentes tipos de tags
    
    // NfcA (Android)
    final nfcA = NfcA.from(tag);
    if (nfcA != null) {
      return _bytesToHex(nfcA.identifier);
    }

    // NfcB (Android)
    final nfcB = NfcB.from(tag);
    if (nfcB != null) {
      return _bytesToHex(nfcB.identifier);
    }

    // NfcF (Android - FeliCa)
    final nfcF = NfcF.from(tag);
    if (nfcF != null) {
      return _bytesToHex(nfcF.identifier);
    }

    // NfcV (Android - ISO 15693)
    final nfcV = NfcV.from(tag);
    if (nfcV != null) {
      return _bytesToHex(nfcV.identifier);
    }

    // ISO7816 (iOS)
    final iso7816 = Iso7816.from(tag);
    if (iso7816 != null) {
      return _bytesToHex(iso7816.identifier);
    }

    // MiFare (iOS)
    final miFare = MiFare.from(tag);
    if (miFare != null) {
      return _bytesToHex(miFare.identifier);
    }

    // FeliCa (iOS)
    final feliCa = FeliCa.from(tag);
    if (feliCa != null) {
      return _bytesToHex(feliCa.currentIDm);
    }

    return null;
  }

  /// Convierte bytes a string hexadecimal
  String _bytesToHex(Uint8List bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(':').toUpperCase();
  }
}
