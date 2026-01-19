---
description: Crear pantalla de login conectada desde onboarding
---

# Crear Pantalla de Login

Este workflow crea la pantalla de login con el diseño de Rafiki y la conecta con el flujo de onboarding.

## Contexto

La pantalla de login incluye:
- Logo de Rafiki con círculos concéntricos
- Campos de Usuario (ID de Empleado) y Contraseña
- Botón "Iniciar Sesión"
- Iconos de roles: Recolector e Inspector
- Footer con versión y copyright
- Toggle de tema oscuro/claro

## Pasos

### 1. Crear widget del logo de Rafiki

Crear archivo `lib/widgets/rafiki_logo.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class RafikiLogo extends StatelessWidget {
  final double size;

  const RafikiLogo({
    super.key,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: RafikiLogoPainter(),
      ),
    );
  }
}

class RafikiLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Background circle (light pink)
    final bgPaint = Paint()
      ..color = AppColors.primary.withOpacity(0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxRadius, bgPaint);

    // Concentric circles
    final circlePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Draw 4 concentric circles
    final radii = [maxRadius * 0.85, maxRadius * 0.65, maxRadius * 0.45, maxRadius * 0.25];
    for (final radius in radii) {
      canvas.drawCircle(center, radius, circlePaint);
    }

    // Center dot
    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxRadius * 0.08, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

### 2. Crear widget de input personalizado

Crear archivo `lib/widgets/custom_text_field.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.controller,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusDefault),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 16,
              ),
              prefixIcon: Icon(
                prefixIcon,
                color: Colors.grey.shade400,
                size: 22,
              ),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
```

### 3. Crear pantalla de login

Crear archivo `lib/screens/login_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/rafiki_logo.dart';
import '../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isDarkMode = false;

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    // TODO: Implement actual theme switching
  }

  void _handleLogin() {
    final userId = _userController.text.trim();
    final password = _passwordController.text;

    if (userId.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa tu ID y contraseña'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // TODO: Implement actual authentication
    // For now, navigate to home
    Navigator.pushReplacementNamed(context, '/home');
  }

  void _handleForgotPassword() {
    // TODO: Implement forgot password flow
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Funcionalidad próximamente'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Theme toggle button
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: _toggleTheme,
                  icon: Icon(
                    _isDarkMode ? Icons.light_mode : Icons.dark_mode,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Logo
              const RafikiLogo(size: 100),
              const SizedBox(height: 24),
              // Title
              const Text(
                'rafiki',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'INDUSTRIAL RECYCLING',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade500,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 48),
              // User field
              CustomTextField(
                label: 'Usuario',
                hintText: 'ID de Empleado',
                prefixIcon: Icons.person_outline,
                controller: _userController,
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 20),
              // Password field
              CustomTextField(
                label: 'Contraseña',
                hintText: '••••••••',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscurePassword,
                controller: _passwordController,
                suffixIcon: IconButton(
                  onPressed: _togglePasswordVisibility,
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Forgot password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _handleForgotPassword,
                  child: const Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Login button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'INICIAR SESIÓN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.login, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              // Role icons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildRoleIcon(Icons.local_shipping_outlined, 'Recolector'),
                  const SizedBox(width: 32),
                  _buildRoleIcon(Icons.assignment_outlined, 'Inspector'),
                ],
              ),
              const SizedBox(height: 32),
              // Footer
              Text(
                'Rafiki v2.4.0 © 2024',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Circular Economy Systems',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: Colors.grey.shade500,
            size: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
```

### 4. Actualizar main.dart con la ruta de login

Editar `lib/main.dart` para reemplazar `LoginPlaceholderScreen` con `LoginScreen`:

```dart
import 'package:flutter/material.dart';
import 'utils/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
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
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/nfc-scan': (context) => const NfcScanScreen(),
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
```

### 5. Verificar navegación en onboarding_screen.dart

Asegurarse de que el botón "Iniciar Sesión" en `onboarding_screen.dart` navegue correctamente:

```dart
// En el método build(), el botón secundario debe tener:
OutlinedButton(
  onPressed: () {
    Navigator.pushNamed(context, '/login');
  },
  child: const Text('Iniciar Sesión'),
),
```

// turbo
### 6. Verificar compilación

```bash
flutter analyze
```

## Flujo de Navegación

```
/onboarding
    │
    ├── [Botón "Comenzar"] ──────► /home
    │
    └── [Botón "Iniciar Sesión"] ► /login
                                      │
                                      └── [Login exitoso] ► /home
                                                              │
                                                              └── [Escanear NFC] ► /nfc-scan
```

## Estructura de Archivos Creados

```
lib/
├── main.dart                          # Actualizado con rutas
├── widgets/
│   ├── rafiki_logo.dart               # Logo con círculos concéntricos
│   └── custom_text_field.dart         # Input personalizado
└── screens/
    └── login_screen.dart              # Pantalla de login
```

## Verificación Final

- [ ] `rafiki_logo.dart` creado con círculos concéntricos
- [ ] `custom_text_field.dart` creado
- [ ] `login_screen.dart` creado con todos los elementos
- [ ] `main.dart` actualizado con ruta `/login`
- [ ] Navegación desde onboarding a login funciona
- [ ] Campos de usuario y contraseña funcionan
- [ ] Toggle de visibilidad de contraseña funciona
- [ ] Botón de login navega a home
- [ ] App compila sin errores

## Elementos de la Pantalla de Login

| Elemento | Descripción |
|----------|-------------|
| Logo | Círculos concéntricos en rosa (#E6086A) |
| Título | "rafiki" + "INDUSTRIAL RECYCLING" |
| Campo Usuario | Icon persona + placeholder "ID de Empleado" |
| Campo Contraseña | Icon candado + toggle visibilidad |
| Link | "¿Olvidaste tu contraseña?" |
| Botón | "INICIAR SESIÓN" con flecha |
| Roles | Iconos Recolector e Inspector |
| Footer | "Rafiki v2.4.0 © 2024 Circular Economy Systems" |
