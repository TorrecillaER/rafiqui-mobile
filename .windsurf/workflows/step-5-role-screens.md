---
description: Crear pantallas de Recolector e Inspector con navegación basada en rol
---

# Crear Pantallas por Rol (Recolector e Inspector)

Este workflow implementa la selección de rol en el login y crea las pantallas principales para cada tipo de usuario.

## Contexto

- **Recolector**: Gestiona rutas de recolección de paneles solares
  - Footer con 4 tabs: Rutas, Historial, Escanear, Perfil
- **Inspector**: Escanea e identifica paneles en planta
  - Footer con 3 tabs: Inicio, Identificar, Historial

## Pasos

### 1. Crear enum de roles

Crear archivo `lib/models/user_role.dart`:

```dart
enum UserRole {
  collector, // Recolector
  inspector, // Inspector
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.collector:
        return 'Recolector';
      case UserRole.inspector:
        return 'Inspector';
    }
  }

  String get routeName {
    switch (this) {
      case UserRole.collector:
        return '/collector';
      case UserRole.inspector:
        return '/inspector';
    }
  }
}
```

### 2. Crear modelo de ruta de recolección

Crear archivo `lib/models/collection_route.dart`:

```dart
enum RouteStatus {
  pending,    // Pendiente
  inProgress, // En progreso
  completed,  // Completada
  scheduled,  // Programada
}

extension RouteStatusExtension on RouteStatus {
  String get displayName {
    switch (this) {
      case RouteStatus.pending:
        return 'PENDIENTE';
      case RouteStatus.inProgress:
        return 'EN RUTA';
      case RouteStatus.completed:
        return 'COMPLETADA';
      case RouteStatus.scheduled:
        return 'PROGRAMADA';
    }
  }

  Color get color {
    switch (this) {
      case RouteStatus.pending:
        return const Color(0xFFF59E0B); // Amber
      case RouteStatus.inProgress:
        return const Color(0xFF10B981); // Green
      case RouteStatus.completed:
        return const Color(0xFF6B7280); // Gray
      case RouteStatus.scheduled:
        return const Color(0xFF3B82F6); // Blue
    }
  }
}

class CollectionRoute {
  final String id;
  final String title;
  final String address;
  final String panelInfo;
  final String timeSlot;
  final RouteStatus status;
  final String? phoneNumber;

  CollectionRoute({
    required this.id,
    required this.title,
    required this.address,
    required this.panelInfo,
    required this.timeSlot,
    required this.status,
    this.phoneNumber,
  });
}
```

### 3. Actualizar login_screen.dart con selección de rol

Editar `lib/screens/login_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/rafiki_logo.dart';
import '../widgets/custom_text_field.dart';
import '../models/user_role.dart';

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
  UserRole _selectedRole = UserRole.collector;

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _selectRole(UserRole role) {
    setState(() {
      _selectedRole = role;
    });
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  void _handleLogin() {
    final userId = _userController.text.trim();
    final password = _passwordController.text;

    // Validate email format
    if (!_isValidEmail(userId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un email válido'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Validate password (minimum 6 characters)
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La contraseña debe tener al menos 6 caracteres'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Navigate based on selected role
    Navigator.pushReplacementNamed(context, _selectedRole.routeName);
  }

  void _handleForgotPassword() {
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
                hintText: 'correo@ejemplo.com',
                prefixIcon: Icons.person_outline,
                controller: _userController,
                keyboardType: TextInputType.emailAddress,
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
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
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
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Login button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'INICIAR SESIÓN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.login, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              // Roles selection
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildRoleSelector(
                    UserRole.collector,
                    Icons.local_shipping,
                  ),
                  const SizedBox(width: 32),
                  _buildRoleSelector(
                    UserRole.inspector,
                    Icons.fact_check,
                  ),
                ],
              ),
              const SizedBox(height: 48),
              // Footer
              Text(
                'Rafiki v2.4.0 © 2024',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Circular Economy Systems',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelector(UserRole role, IconData icon) {
    final isSelected = _selectedRole == role;
    
    return GestureDetector(
      onTap: () => _selectRole(role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.grey.shade100,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.primary : Colors.grey.shade400,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              role.displayName,
              style: TextStyle(
                color: isSelected ? AppColors.primary : Colors.grey.shade400,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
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

### 4. Crear pantalla principal del Recolector

Crear archivo `lib/screens/collector/collector_home_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/collection_route.dart';

class CollectorHomeScreen extends StatefulWidget {
  const CollectorHomeScreen({super.key});

  @override
  State<CollectorHomeScreen> createState() => _CollectorHomeScreenState();
}

class _CollectorHomeScreenState extends State<CollectorHomeScreen> {
  int _currentIndex = 0;

  // Mock data
  final String _userName = 'Carlos';
  final int _pendingRoutes = 3;
  final int _completedRoutes = 12;
  final int _totalKm = 4;

  final List<CollectionRoute> _routes = [
    CollectionRoute(
      id: 'RFK-8821',
      title: 'Parque Solar del Valle',
      address: 'Carr. Nacional km 45, Monterrey NL',
      panelInfo: '120 Paneles (Tipo A)',
      timeSlot: 'Hoy, 10:00 AM - 12:00 PM',
      status: RouteStatus.inProgress,
      phoneNumber: '+52 81 1234 5678',
    ),
    CollectionRoute(
      id: 'RFK-8822',
      title: 'Residencial Cumbres',
      address: 'Av. Paseo de los Leones 234',
      panelInfo: '15 Paneles (Residencial)',
      timeSlot: 'Hoy, 2:00 PM',
      status: RouteStatus.pending,
      phoneNumber: '+52 81 9876 5432',
    ),
    CollectionRoute(
      id: 'RFK-8825',
      title: 'Fábrica Textil Norte',
      address: 'Av. Industrial 88, Saltillo',
      panelInfo: '200 Paneles (Dañados)',
      timeSlot: 'Programada para mañana',
      status: RouteStatus.scheduled,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: _buildBody(),
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Open chat/support
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.chat_bubble, color: Colors.white),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildRoutesView();
      case 1:
        return _buildHistoryView();
      case 2:
        return _buildScanView();
      case 3:
        return _buildProfileView();
      default:
        return _buildRoutesView();
    }
  }

  Widget _buildRoutesView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(),
          const SizedBox(height: 24),
          // Greeting
          Row(
            children: [
              Text(
                'Hola, $_userName ',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Text('👋', style: TextStyle(fontSize: 24)),
            ],
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              children: [
                const TextSpan(text: 'Tienes '),
                TextSpan(
                  text: '$_pendingRoutes recolecciones',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const TextSpan(text: ' pendientes hoy.'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Stats cards
          _buildStatsRow(),
          const SizedBox(height: 24),
          // Routes section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mis Rutas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  // TODO: Open map view
                },
                child: const Text(
                  'VER MAPA',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Route cards
          ..._routes.map((route) => _buildRouteCard(route)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        // Logo
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text(
              'R',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rafiki',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'PANEL RECYCLER',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade500,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const Spacer(),
        // Notification bell
        IconButton(
          onPressed: () {
            // TODO: Show notifications
          },
          icon: const Icon(
            Icons.notifications_outlined,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCard('PENDIENTES', '$_pendingRoutes', AppColors.oxfordBlue),
        const SizedBox(width: 12),
        _buildStatCard('COMPLETADAS', '$_completedRoutes', AppColors.secondary),
        const SizedBox(width: 12),
        _buildStatCard('KM', '$_totalKm', AppColors.secondary),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color valueColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteCard(CollectionRoute route) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.local_shipping,
                  color: Colors.grey.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            route.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: route.status.color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            route.status.displayName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: #${route.id}',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Details
          _buildRouteDetail(Icons.location_on_outlined, route.address),
          const SizedBox(height: 8),
          _buildRouteDetail(Icons.solar_power_outlined, route.panelInfo),
          const SizedBox(height: 8),
          _buildRouteDetail(Icons.access_time, route.timeSlot),
          const SizedBox(height: 16),
          // Actions
          if (route.status == RouteStatus.inProgress)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Call
                    },
                    icon: const Icon(Icons.phone, size: 18),
                    label: const Text('Llamar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: BorderSide(color: Colors.grey.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Start route
                    },
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: const Text('Iniciar Ruta'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: AppColors.oxfordBlue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            )
          else if (route.status == RouteStatus.pending)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  // TODO: View details
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: BorderSide(color: Colors.grey.shade300),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Ver Detalles'),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                route.timeSlot,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRouteDetail(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryView() {
    return const Center(
      child: Text('Historial - Por implementar'),
    );
  }

  Widget _buildScanView() {
    return const Center(
      child: Text('Escanear - Por implementar'),
    );
  }

  Widget _buildProfileView() {
    return const Center(
      child: Text('Perfil - Por implementar'),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.route, 'Rutas'),
              _buildNavItem(1, Icons.history, 'Historial'),
              _buildNavItem(2, Icons.qr_code_scanner, 'Escanear'),
              _buildNavItem(3, Icons.person_outline, 'Perfil'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : Colors.grey.shade400,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : Colors.grey.shade400,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 5. Crear pantalla principal del Inspector

Crear archivo `lib/screens/inspector/inspector_home_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class InspectorHomeScreen extends StatefulWidget {
  const InspectorHomeScreen({super.key});

  @override
  State<InspectorHomeScreen> createState() => _InspectorHomeScreenState();
}

class _InspectorHomeScreenState extends State<InspectorHomeScreen> {
  int _currentIndex = 1; // Start on "Identificar" tab

  // Mock data
  final String _currentLot = 'REQ-2025';
  final String _currentLocation = 'Planta Norte • Recepción';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: _buildBody(),
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Open chat/support
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.chat_bubble, color: Colors.white),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeView();
      case 1:
        return _buildIdentifyView();
      case 2:
        return _buildHistoryView();
      default:
        return _buildIdentifyView();
    }
  }

  Widget _buildHomeView() {
    return const Center(
      child: Text('Inicio - Por implementar'),
    );
  }

  Widget _buildIdentifyView() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Header
          _buildHeader(),
          const SizedBox(height: 16),
          // Context card
          _buildContextCard(),
          const SizedBox(height: 32),
          // NFC Scanner illustration
          _buildScannerIllustration(),
          const SizedBox(height: 24),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Listo para escanear',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Instructions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Text(
                  'Acerca el celular al NFC del panel',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Mantén el dispositivo cerca de la etiqueta hasta sentir la vibración.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Manual ID button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  _showManualIdDialog();
                },
                icon: const Icon(Icons.keyboard),
                label: const Text('Ingresar ID Manualmente'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: BorderSide(color: Colors.grey.shade300),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Report issue link
          TextButton(
            onPressed: () {
              // TODO: Report issue
            },
            child: const Text(
              '¿Problemas con el tag? Reportar Incidencia',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Logo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.recycling,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'rafiki',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'INSPECTOR',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          // Menu button
          IconButton(
            onPressed: () {
              // TODO: Open menu
            },
            icon: const Icon(
              Icons.menu,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContextCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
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
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Lote #$_currentLot',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _currentLocation,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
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
    );
  }

  Widget _buildScannerIllustration() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.secondary.withOpacity(0.1),
      ),
      child: Center(
        child: Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // NFC icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.primary,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.nfc,
                  size: 50,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showManualIdDialog() {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ingresar ID Manualmente'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Ej: RFK-8821',
            labelText: 'ID del Panel',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Navigator.pop(context);
                // TODO: Process manual ID
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Buscando panel: ${controller.text}'),
                  ),
                );
              }
            },
            child: const Text('Buscar'),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryView() {
    return const Center(
      child: Text('Historial - Por implementar'),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_outlined, 'Inicio'),
              _buildNavItem(1, Icons.qr_code_scanner, 'Identificar', isCenter: true),
              _buildNavItem(2, Icons.history, 'Historial'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, {bool isCenter = false}) {
    final isSelected = _currentIndex == index;
    
    if (isCenter) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.secondary : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.oxfordBlue : Colors.grey.shade400,
                size: 28,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.oxfordBlue : Colors.grey.shade400,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : Colors.grey.shade400,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : Colors.grey.shade400,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 6. Actualizar main.dart con nuevas rutas

Editar `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'utils/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/collector/collector_home_screen.dart';
import 'screens/inspector/inspector_home_screen.dart';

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
      initialRoute: '/',
      routes: {
        '/': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/collector': (context) => const CollectorHomeScreen(),
        '/inspector': (context) => const InspectorHomeScreen(),
        '/home': (context) => const CollectorHomeScreen(), // Default to collector
      },
    );
  }
}
```

// turbo
### 7. Crear carpetas para las pantallas

```bash
mkdir -p lib/screens/collector lib/screens/inspector
```

// turbo
### 8. Verificar compilación

```bash
flutter analyze
```

## Flujo de Navegación

```
/onboarding
    │
    └── [Iniciar Sesión] ──► /login
                                │
                                ├── [Rol: Recolector] ──► /collector
                                │                            │
                                │                            ├── Rutas (Home)
                                │                            ├── Historial
                                │                            ├── Escanear
                                │                            └── Perfil
                                │
                                └── [Rol: Inspector] ───► /inspector
                                                             │
                                                             ├── Inicio
                                                             ├── Identificar (Home)
                                                             └── Historial
```

## Estructura de Archivos

```
lib/
├── main.dart                                    # Rutas actualizadas
├── models/
│   ├── user_role.dart                          # Enum de roles
│   └── collection_route.dart                   # Modelo de rutas
└── screens/
    ├── login_screen.dart                       # Actualizado con selección de rol
    ├── collector/
    │   └── collector_home_screen.dart          # Pantalla principal recolector
    └── inspector/
        └── inspector_home_screen.dart          # Pantalla principal inspector
```

## Verificación Final

- [ ] `user_role.dart` creado con enum y extensiones
- [ ] `collection_route.dart` creado con modelo de rutas
- [ ] `login_screen.dart` actualizado con selección de rol
- [ ] `collector_home_screen.dart` creado con 4 tabs
- [ ] `inspector_home_screen.dart` creado con 3 tabs
- [ ] `main.dart` actualizado con rutas `/collector` y `/inspector`
- [ ] Validación de email funciona
- [ ] Validación de contraseña (mín 6 caracteres) funciona
- [ ] Selección de rol visual funciona
- [ ] Navegación condicional basada en rol funciona
- [ ] App compila sin errores

## Validaciones de Login

| Campo | Validación |
|-------|------------|
| Email | Formato válido (regex) |
| Contraseña | Mínimo 6 caracteres |
| Rol | Selección obligatoria (default: Recolector) |
