import 'package:flutter/material.dart';
import '../services/api_client.dart';

class ConnectionStatus extends StatefulWidget {
  const ConnectionStatus({super.key});

  @override
  State<ConnectionStatus> createState() => _ConnectionStatusState();
}

class _ConnectionStatusState extends State<ConnectionStatus> {
  bool _isConnected = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    setState(() => _isChecking = true);
    
    try {
      final response = await ApiClient.instance.dio.get('/health');
      setState(() {
        _isConnected = response.statusCode == 200;
        _isChecking = false;
      });
    } catch (e) {
      setState(() {
        _isConnected = false;
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Chip(
        avatar: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: Text('Verificando...'),
      );
    }

    return Chip(
      avatar: Icon(
        _isConnected ? Icons.cloud_done : Icons.cloud_off,
        size: 18,
        color: _isConnected ? Colors.green : Colors.red,
      ),
      label: Text(_isConnected ? 'Conectado' : 'Sin conexión'),
      backgroundColor: _isConnected 
          ? Colors.green.withValues(alpha: 0.1) 
          : Colors.red.withValues(alpha: 0.1),
    );
  }
}
