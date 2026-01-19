import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_client.dart';
import 'providers/collector_provider.dart';
import 'providers/inspector_provider.dart';
import 'utils/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/collector/collector_home_screen.dart';
import 'screens/inspector/inspector_home_screen.dart';
import 'screens/inspector/inspector_scan_screen.dart';
import 'screens/inspector/inspection_form_screen.dart';
import 'screens/nfc_scan_screen.dart';
import 'screens/qr_scan_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Cargar token guardado si existe
  await ApiClient.instance.loadToken();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CollectorProvider()),
        ChangeNotifierProvider(create: (_) => InspectorProvider()),
      ],
      child: const RafiquiOperatorsApp(),
    ),
  );
}

class RafiquiOperatorsApp extends StatelessWidget {
  const RafiquiOperatorsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rafiqui Operators',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/collector': (context) => const CollectorHomeScreen(),
        '/inspector': (context) => const InspectorHomeScreen(),
        '/inspector/scan': (context) => const InspectorScanScreen(),
        '/inspector/inspect': (context) => const InspectionFormScreen(),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rafiqui Operators'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.solar_power,
              size: 80,
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            const Text(
              'Sistema de Gestión\nde Paneles Solares',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NfcScanScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.nfc),
              label: const Text('Escanear Tag NFC'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const QrScanScreen(),
                  ),
                );
                
                if (result != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('QR Detectado: $result')),
                  );
                }
              },
              icon: const Icon(Icons.qr_code),
              label: const Text('Escanear Código QR'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
