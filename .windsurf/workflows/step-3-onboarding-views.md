---
description: Crear vistas de onboarding con tema global y carrusel
---

# Crear Vistas de Onboarding

Este workflow configura el tema global de la app y crea las pantallas de onboarding con un carrusel de 3 slides.

## Contexto

El onboarding presenta las 3 funcionalidades principales de Rafiqui:
1. **Economía Circular** - Gestión del ciclo de vida de paneles solares
2. **Primera Milla** - Logística de recolección con rutas y rastreo
3. **Triage Inteligente** - Decisión de destino: Reuso, Reciclaje o Arte

## Pasos

### 1. Crear archivo de constantes de tema

Crear archivo `lib/utils/app_theme.dart`:

```dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFFE6086A); // Razzmatazz
  static const Color secondary = Color(0xFF93E1D8); // Tiffany Blue
  
  // Background colors
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF102038); // Oxford Blue
  static const Color oxfordBlue = Color(0xFF102038);
  
  // Text colors
  static const Color textPrimary = Color(0xFF102038);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFFFFFFFF);
  
  // Accent colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
}

class AppTheme {
  static const String fontFamily = 'Montserrat';
  
  static const double borderRadiusDefault = 12.0;
  static const double borderRadiusXl = 16.0;
  static const double borderRadius2xl = 24.0;
  static const double borderRadius3xl = 32.0;
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.backgroundLight,
        background: AppColors.backgroundLight,
      ),
      scaffoldBackgroundColor: AppColors.backgroundLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundLight,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textLight,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius3xl),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius3xl),
          ),
          side: BorderSide(color: Colors.grey.shade300),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        displayMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        headlineLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          color: AppColors.textSecondary,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
        labelLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
```

### 2. Crear modelo de datos para onboarding

Crear archivo `lib/models/onboarding_item.dart`:

```dart
import 'package:flutter/material.dart';

class OnboardingItem {
  final String title;
  final String highlightedWord;
  final String description;
  final List<OnboardingFeature> features;
  final Widget illustration;

  OnboardingItem({
    required this.title,
    required this.highlightedWord,
    required this.description,
    required this.features,
    required this.illustration,
  });
}

class OnboardingFeature {
  final IconData icon;
  final String label;
  final Color? iconColor;

  OnboardingFeature({
    required this.icon,
    required this.label,
    this.iconColor,
  });
}
```

### 3. Crear widget de ilustración circular

Crear archivo `lib/widgets/circular_illustration.dart`:

```dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class CircularIllustration extends StatelessWidget {
  final Widget centerIcon;
  final List<FloatingIcon> floatingIcons;

  const CircularIllustration({
    super.key,
    required this.centerIcon,
    this.floatingIcons = const [],
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Dashed circle
          CustomPaint(
            size: const Size(220, 220),
            painter: DashedCirclePainter(
              color: AppColors.secondary.withOpacity(0.5),
            ),
          ),
          // Center card with icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(child: centerIcon),
          ),
          // Floating icons
          ...floatingIcons.map((icon) => Positioned(
            left: icon.left,
            right: icon.right,
            top: icon.top,
            bottom: icon.bottom,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: icon.backgroundColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: icon.backgroundColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon.icon,
                color: Colors.white,
                size: 22,
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class FloatingIcon {
  final IconData icon;
  final Color backgroundColor;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;

  FloatingIcon({
    required this.icon,
    required this.backgroundColor,
    this.left,
    this.right,
    this.top,
    this.bottom,
  });
}

class DashedCirclePainter extends CustomPainter {
  final Color color;

  DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    const dashCount = 60;
    const dashLength = 0.06;
    const gapLength = 0.04;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = (i * (dashLength + gapLength)) * 2 * math.pi;
      final sweepAngle = dashLength * 2 * math.pi;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

### 4. Crear widget de ilustración para Triage (Slide 3)

Crear archivo `lib/widgets/triage_illustration.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class TriageIllustration extends StatelessWidget {
  const TriageIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Dashed arc (partial circle)
          CustomPaint(
            size: const Size(240, 240),
            painter: DashedArcPainter(
              color: AppColors.secondary.withOpacity(0.4),
            ),
          ),
          // Center card - Checklist
          Positioned(
            child: Container(
              width: 80,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_box_outlined,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
          // RECICLA card (top right)
          Positioned(
            top: 20,
            right: 30,
            child: _buildLabelCard(
              'RECICLA',
              AppColors.oxfordBlue,
              Icons.recycling,
            ),
          ),
          // REUSA card (left)
          Positioned(
            left: 10,
            top: 80,
            child: _buildLabelCard(
              'REUSA',
              AppColors.secondary,
              Icons.bolt,
            ),
          ),
          // ARTE card (bottom right)
          Positioned(
            right: 20,
            bottom: 60,
            child: _buildLabelCard(
              'ARTE',
              AppColors.primary,
              Icons.palette,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelCard(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class DashedArcPainter extends CustomPainter {
  final Color color;

  DashedArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    const dashCount = 40;
    const startAngle = 0.3;
    const totalAngle = 4.5;

    for (int i = 0; i < dashCount; i++) {
      final angle = startAngle + (i / dashCount) * totalAngle;
      final dashLength = 0.08;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        angle,
        dashLength,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

### 5. Crear pantalla de onboarding

Crear archivo `lib/screens/onboarding_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/onboarding_item.dart';
import '../widgets/circular_illustration.dart';
import '../widgets/triage_illustration.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingItem> _items = [
    // Slide 1: Economía Circular
    OnboardingItem(
      title: 'Impulsa la Economía',
      highlightedWord: 'Circular',
      description: 'Gestiona el ciclo de vida de paneles solares, desde la recolección hasta la extracción de materiales valiosos.',
      features: [
        OnboardingFeature(
          icon: Icons.percent,
          label: '98%\nRecuperable',
          iconColor: AppColors.primary,
        ),
        OnboardingFeature(
          icon: Icons.verified,
          label: 'Ind\nEstándar',
          iconColor: AppColors.secondary,
        ),
      ],
      illustration: CircularIllustration(
        centerIcon: Icon(
          Icons.solar_power,
          size: 50,
          color: AppColors.primary,
        ),
        floatingIcons: [
          FloatingIcon(
            icon: Icons.recycling,
            backgroundColor: AppColors.primary,
            right: 30,
            top: 40,
          ),
          FloatingIcon(
            icon: Icons.local_shipping,
            backgroundColor: AppColors.secondary,
            left: 30,
            bottom: 60,
          ),
        ],
      ),
    ),
    // Slide 2: Primera Milla
    OnboardingItem(
      title: 'Gestión de',
      highlightedWord: 'Primera Milla',
      description: 'Simplifica la logística de recolección. Asigna rutas, verifica cargas y conecta recolectores con plantas.',
      features: [
        OnboardingFeature(
          icon: Icons.route,
          label: 'RUTAS',
          iconColor: AppColors.primary,
        ),
        OnboardingFeature(
          icon: Icons.qr_code_scanner,
          label: 'RASTREO',
          iconColor: AppColors.secondary,
        ),
      ],
      illustration: CircularIllustration(
        centerIcon: Icon(
          Icons.local_shipping,
          size: 50,
          color: AppColors.primary,
        ),
        floatingIcons: [
          FloatingIcon(
            icon: Icons.inventory_2,
            backgroundColor: AppColors.primary,
            right: 30,
            top: 40,
          ),
          FloatingIcon(
            icon: Icons.receipt_long,
            backgroundColor: AppColors.secondary,
            left: 30,
            bottom: 60,
          ),
        ],
      ),
    ),
    // Slide 3: Triage Inteligente
    OnboardingItem(
      title: 'Triage',
      highlightedWord: 'Inteligente',
      description: 'Diagnostica y decide el destino de cada panel: Reuso, Reciclaje o Arte con precisión industrial.',
      features: [
        OnboardingFeature(
          icon: Icons.call_split,
          label: '3 VÍAS',
          iconColor: AppColors.primary,
        ),
        OnboardingFeature(
          icon: Icons.verified_user,
          label: '100% TRAZABLE',
          iconColor: AppColors.secondary,
        ),
      ],
      illustration: const TriageIllustration(),
    ),
  ];

  void _nextPage() {
    if (_currentPage < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToHome();
    }
  }

  void _navigateToHome() {
    // TODO: Navigate to home or login screen
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _skipOnboarding() {
    _navigateToHome();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _skipOnboarding,
                  child: Text(
                    'Omitir',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _items.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildPage(_items[index]);
                },
              ),
            ),
            // Page indicator
            _buildPageIndicator(),
            const SizedBox(height: 24),
            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Primary button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentPage == _items.length - 1
                                ? 'Comenzar'
                                : 'Siguiente',
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Secondary button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        // TODO: Navigate to login
                        Navigator.pushNamed(context, '/login');
                      },
                      child: const Text('Iniciar Sesión'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(flex: 1),
          // Illustration
          item.illustration,
          const Spacer(flex: 1),
          // Title with highlighted word
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: Theme.of(context).textTheme.displayMedium,
              children: [
                TextSpan(text: '${item.title} '),
                TextSpan(
                  text: item.highlightedWord,
                  style: TextStyle(color: AppColors.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Description
          Text(
            item.description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          // Features
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: item.features.asMap().entries.map((entry) {
              final feature = entry.value;
              final isLast = entry.key == item.features.length - 1;
              
              return Row(
                children: [
                  _buildFeature(feature),
                  if (!isLast) ...[
                    const SizedBox(width: 16),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(width: 16),
                  ],
                ],
              );
            }).toList(),
          ),
          const Spacer(flex: 1),
        ],
      ),
    );
  }

  Widget _buildFeature(OnboardingFeature feature) {
    return Column(
      children: [
        Icon(
          feature.icon,
          color: feature.iconColor ?? AppColors.primary,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          feature.label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_items.length, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
```

### 6. Actualizar main.dart con tema y rutas

Editar `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'utils/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/nfc_scan_screen.dart';

void main() {
  runApp(const RafiquiOperatorsApp());
}

class RafiquiOperatorsApp extends StatelessWidget {
  const RafiquiOperatorsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rafiqui Operators',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/home': (context) => const HomeScreen(),
        '/nfc-scan': (context) => const NfcScanScreen(),
        '/login': (context) => const LoginPlaceholderScreen(),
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
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.solar_power,
              size: 80,
              color: AppColors.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Sistema de Gestión\nde Paneles Solares',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/nfc-scan');
              },
              icon: const Icon(Icons.nfc),
              label: const Text('Escanear Tag NFC'),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPlaceholderScreen extends StatelessWidget {
  const LoginPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar Sesión'),
      ),
      body: const Center(
        child: Text('Pantalla de Login - Por implementar'),
      ),
    );
  }
}
```

### 7. Agregar fuente Montserrat

Editar `pubspec.yaml` para agregar Google Fonts:

```yaml
dependencies:
  flutter:
    sdk: flutter
  nfc_manager: ^3.3.0
  google_fonts: ^6.1.0
```

O descargar la fuente Montserrat y agregarla localmente:

1. Descargar de https://fonts.google.com/specimen/Montserrat
2. Crear carpeta `assets/fonts/`
3. Agregar archivos `.ttf`
4. Configurar en `pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: Montserrat
      fonts:
        - asset: assets/fonts/Montserrat-Regular.ttf
        - asset: assets/fonts/Montserrat-Medium.ttf
          weight: 500
        - asset: assets/fonts/Montserrat-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Montserrat-Bold.ttf
          weight: 700
```

// turbo
### 8. Instalar dependencias

```bash
flutter pub get
```

// turbo
### 9. Verificar compilación

```bash
flutter analyze
```

## Estructura de Archivos Creados

```
lib/
├── main.dart                          # Actualizado con rutas
├── utils/
│   └── app_theme.dart                 # Colores, fuentes, tema global
├── models/
│   └── onboarding_item.dart           # Modelo de datos onboarding
├── widgets/
│   ├── circular_illustration.dart     # Widget ilustración circular
│   └── triage_illustration.dart       # Widget ilustración triage
└── screens/
    └── onboarding_screen.dart         # Pantalla principal onboarding
```

## Verificación Final

- [ ] `app_theme.dart` creado con colores y tema
- [ ] `onboarding_item.dart` creado
- [ ] `circular_illustration.dart` creado
- [ ] `triage_illustration.dart` creado
- [ ] `onboarding_screen.dart` creado con carrusel de 3 slides
- [ ] `main.dart` actualizado con rutas
- [ ] Fuente Montserrat configurada
- [ ] App compila sin errores
- [ ] Carrusel funciona con swipe y botones

## Contenido de los 3 Slides

| Slide | Título | Descripción | Features |
|-------|--------|-------------|----------|
| 1 | Impulsa la Economía **Circular** | Gestiona el ciclo de vida de paneles solares... | 98% Recuperable, Ind Estándar |
| 2 | Gestión de **Primera Milla** | Simplifica la logística de recolección... | RUTAS, RASTREO |
| 3 | Triage **Inteligente** | Diagnostica y decide el destino de cada panel... | 3 VÍAS, 100% TRAZABLE |
