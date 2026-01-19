---
description: Crear pantalla de perfil con flujo de datos para Recolector
---

# Crear Pantalla de Perfil de Usuario

Este workflow implementa la pantalla de perfil con información personal, preferencias y preparación para integración con endpoints.

## Contexto

La pantalla de perfil incluye:
- Header con "Rafiki" + "CONFIGURACIÓN" + notificaciones
- Sección "Perfil de Usuario" con avatar, nombre, rol e ID
- Información Personal (nombre, correo, teléfono, zona)
- Preferencias (notificaciones push, idioma, Face ID)
- Botones "Guardar Cambios" y "Cerrar Sesión"
- Footer con versión de la app

## Pasos

### 1. Crear modelo de usuario

Crear archivo `lib/models/user_profile.dart`:

```dart
class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String assignedZone;
  final String role;
  final String? avatarUrl;
  final UserPreferences preferences;

  UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.assignedZone,
    required this.role,
    this.avatarUrl,
    required this.preferences,
  });

  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.substring(0, 2).toUpperCase();
  }

  // Factory constructor for API response
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      assignedZone: json['assignedZone'] as String,
      role: json['role'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      preferences: UserPreferences.fromJson(
        json['preferences'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'assignedZone': assignedZone,
      'role': role,
      'avatarUrl': avatarUrl,
      'preferences': preferences.toJson(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? assignedZone,
    String? role,
    String? avatarUrl,
    UserPreferences? preferences,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      assignedZone: assignedZone ?? this.assignedZone,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      preferences: preferences ?? this.preferences,
    );
  }
}

class UserPreferences {
  final bool pushNotifications;
  final String language;
  final bool biometricEnabled;

  UserPreferences({
    this.pushNotifications = true,
    this.language = 'Español',
    this.biometricEnabled = false,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      language: json['language'] as String? ?? 'Español',
      biometricEnabled: json['biometricEnabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pushNotifications': pushNotifications,
      'language': language,
      'biometricEnabled': biometricEnabled,
    };
  }

  UserPreferences copyWith({
    bool? pushNotifications,
    String? language,
    bool? biometricEnabled,
  }) {
    return UserPreferences(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      language: language ?? this.language,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }
}
```

### 2. Crear servicio de usuario (preparado para API)

Crear archivo `lib/services/user_service.dart`:

```dart
import '../models/user_profile.dart';

class UserService {
  // Singleton pattern
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  // Current user cache
  UserProfile? _currentUser;

  // Mock data for development
  UserProfile get mockUser => UserProfile(
    id: 'RFK-8821',
    fullName: 'Carlos Jiménez',
    email: 'carlos.j@rafiki.mx',
    phone: '+52 81 8345 6789',
    assignedZone: 'Monterrey Sur - Ruta A',
    role: 'RECOLECTOR',
    preferences: UserPreferences(
      pushNotifications: false,
      language: 'Español',
      biometricEnabled: true,
    ),
  );

  // Get current user
  Future<UserProfile> getCurrentUser() async {
    if (_currentUser != null) {
      return _currentUser!;
    }

    // TODO: Replace with actual API call
    // final response = await http.get(Uri.parse('$baseUrl/users/me'));
    // _currentUser = UserProfile.fromJson(jsonDecode(response.body));
    
    // For now, return mock data
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network
    _currentUser = mockUser;
    return _currentUser!;
  }

  // Update user profile
  Future<UserProfile> updateProfile(UserProfile profile) async {
    // TODO: Replace with actual API call
    // final response = await http.put(
    //   Uri.parse('$baseUrl/users/${profile.id}'),
    //   body: jsonEncode(profile.toJson()),
    // );
    // _currentUser = UserProfile.fromJson(jsonDecode(response.body));
    
    // For now, just update cache
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network
    _currentUser = profile;
    return _currentUser!;
  }

  // Update preferences
  Future<UserPreferences> updatePreferences(UserPreferences preferences) async {
    // TODO: Replace with actual API call
    // final response = await http.patch(
    //   Uri.parse('$baseUrl/users/me/preferences'),
    //   body: jsonEncode(preferences.toJson()),
    // );
    
    await Future.delayed(const Duration(milliseconds: 300));
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(preferences: preferences);
    }
    return preferences;
  }

  // Logout
  Future<void> logout() async {
    // TODO: Clear tokens, call logout endpoint
    // await http.post(Uri.parse('$baseUrl/auth/logout'));
    // await secureStorage.deleteAll();
    
    _currentUser = null;
  }

  // Clear cache
  void clearCache() {
    _currentUser = null;
  }
}
```

### 3. Crear pantalla de perfil

Crear archivo `lib/screens/collector/collector_profile_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/user_service.dart';

class CollectorProfileScreen extends StatefulWidget {
  const CollectorProfileScreen({super.key});

  @override
  State<CollectorProfileScreen> createState() => _CollectorProfileScreenState();
}

class _CollectorProfileScreenState extends State<CollectorProfileScreen> {
  final UserService _userService = UserService();
  
  UserProfile? _user;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasChanges = false;

  // Editable preferences
  late bool _pushNotifications;
  late String _selectedLanguage;
  late bool _biometricEnabled;

  final List<String> _availableLanguages = ['Español', 'English', 'Português'];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = await _userService.getCurrentUser();
      setState(() {
        _user = user;
        _pushNotifications = user.preferences.pushNotifications;
        _selectedLanguage = user.preferences.language;
        _biometricEnabled = user.preferences.biometricEnabled;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar perfil: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _onPreferenceChanged() {
    setState(() {
      _hasChanges = true;
    });
  }

  Future<void> _saveChanges() async {
    if (_user == null || !_hasChanges) return;

    setState(() => _isSaving = true);

    try {
      final newPreferences = UserPreferences(
        pushNotifications: _pushNotifications,
        language: _selectedLanguage,
        biometricEnabled: _biometricEnabled,
      );

      await _userService.updatePreferences(newPreferences);

      setState(() {
        _user = _user!.copyWith(preferences: newPreferences);
        _hasChanges = false;
        _isSaving = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cambios guardados correctamente'),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _userService.logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildProfileCard(),
                    const SizedBox(height: 24),
                    _buildPersonalInfoSection(),
                    const SizedBox(height: 24),
                    _buildPreferencesSection(),
                    const SizedBox(height: 32),
                    _buildActionButtons(),
                    const SizedBox(height: 24),
                    _buildFooter(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Open help/support
        },
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.help_outline, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rafiki',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'CONFIGURACIÓN',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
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
      ),
    );
  }

  Widget _buildProfileCard() {
    if (_user == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Perfil de Usuario',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'EDICIÓN',
                style: TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Avatar and info
        Center(
          child: Column(
            children: [
              // Avatar
              Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.secondary,
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 47,
                      backgroundColor: AppColors.oxfordBlue,
                      child: Text(
                        _user!.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Name
              Text(
                _user!.fullName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              // Role badge and ID
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _user!.role,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.badge_outlined,
                        size: 16,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'ID: ${_user!.id}',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoSection() {
    if (_user == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.person_outline, color: AppColors.oxfordBlue, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Información Personal',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoField('NOMBRE COMPLETO', _user!.fullName),
        _buildInfoField('CORREO ELECTRÓNICO', _user!.email),
        _buildInfoField('TELÉFONO MÓVIL', _user!.phone, icon: Icons.phone),
        _buildInfoField('ZONA ASIGNADA', _user!.assignedZone),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'Contacta a tu supervisor para cambiar de zona.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoField(String label, String value, {IconData? icon}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.settings_outlined, color: AppColors.oxfordBlue, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Preferencias',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Push notifications
        _buildPreferenceToggle(
          icon: Icons.notifications_active_outlined,
          iconColor: AppColors.primary,
          title: 'Notificaciones Push',
          subtitle: 'Alertas de nuevas rutas',
          value: _pushNotifications,
          onChanged: (value) {
            setState(() {
              _pushNotifications = value;
            });
            _onPreferenceChanged();
          },
        ),
        const SizedBox(height: 12),
        // Language
        _buildPreferenceDropdown(
          icon: Icons.language,
          iconColor: AppColors.secondary,
          title: 'Idioma',
          subtitle: 'Lenguaje de la app',
          value: _selectedLanguage,
          options: _availableLanguages,
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedLanguage = value;
              });
              _onPreferenceChanged();
            }
          },
        ),
        const SizedBox(height: 12),
        // Biometric
        _buildPreferenceToggle(
          icon: Icons.fingerprint,
          iconColor: AppColors.secondary,
          title: 'Face ID',
          subtitle: 'Acceso biométrico',
          value: _biometricEnabled,
          onChanged: (value) {
            setState(() {
              _biometricEnabled = value;
            });
            _onPreferenceChanged();
          },
        ),
      ],
    );
  }

  Widget _buildPreferenceToggle({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.secondary,
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceDropdown({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: value,
            items: options.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Text(option),
              );
            }).toList(),
            onChanged: onChanged,
            underline: const SizedBox.shrink(),
            icon: const Icon(Icons.keyboard_arrow_down),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Save button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _hasChanges && !_isSaving ? _saveChanges : null,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check),
            label: Text(_isSaving ? 'Guardando...' : 'Guardar Cambios'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Logout button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar Sesión'),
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
      ],
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Text(
        'Rafiki App v2.4.0 (Build 332)',
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }
}
```

### 4. Integrar en collector_home_screen.dart

Actualizar el método `_buildBody()` en `lib/screens/collector/collector_home_screen.dart`:

```dart
// Importar al inicio del archivo
import 'collector_profile_screen.dart';

// En el método _buildBody(), cambiar case 3:
Widget _buildBody() {
  switch (_currentIndex) {
    case 0:
      return _buildRoutesView();
    case 1:
      return const CollectorHistoryScreen();
    case 2:
      return const CollectorScanScreen();
    case 3:
      return const CollectorProfileScreen();
    default:
      return _buildRoutesView();
  }
}
```

// turbo
### 5. Verificar compilación

```bash
flutter analyze
```

## Estructura de Archivos

```
lib/
├── models/
│   └── user_profile.dart               # Modelo de usuario y preferencias
├── services/
│   └── user_service.dart               # Servicio preparado para API
└── screens/
    └── collector/
        ├── collector_home_screen.dart  # Actualizado
        └── collector_profile_screen.dart # Nueva pantalla
```

## Preparación para Endpoints

El `UserService` está preparado para integración con API:

```dart
// Endpoints esperados:
// GET    /users/me              -> getCurrentUser()
// PUT    /users/{id}            -> updateProfile()
// PATCH  /users/me/preferences  -> updatePreferences()
// POST   /auth/logout           -> logout()
```

Para conectar con tu backend, solo necesitas:
1. Agregar el paquete `http` a `pubspec.yaml`
2. Descomentar las llamadas HTTP en `UserService`
3. Configurar la URL base del API
4. Manejar tokens de autenticación

## Verificación Final

- [ ] `user_profile.dart` creado con modelo y preferencias
- [ ] `user_service.dart` creado con métodos preparados para API
- [ ] `collector_profile_screen.dart` creado con todos los elementos
- [ ] `collector_home_screen.dart` actualizado
- [ ] Header muestra "Rafiki" + "CONFIGURACIÓN"
- [ ] Avatar muestra iniciales del usuario
- [ ] Badge de rol (RECOLECTOR) visible
- [ ] Información personal se muestra correctamente
- [ ] Toggle de notificaciones funciona
- [ ] Dropdown de idioma funciona
- [ ] Toggle de Face ID funciona
- [ ] Botón "Guardar Cambios" se activa al hacer cambios
- [ ] Botón "Cerrar Sesión" muestra confirmación
- [ ] Footer muestra versión de la app
- [ ] App compila sin errores

## Elementos de la Pantalla

| Sección | Elementos |
|---------|-----------|
| Header | Logo "R" + "Rafiki" + "CONFIGURACIÓN" + campana |
| Perfil | Avatar con iniciales + nombre + badge RECOLECTOR + ID |
| Info Personal | Nombre, correo, teléfono, zona asignada |
| Preferencias | Notificaciones (toggle), Idioma (dropdown), Face ID (toggle) |
| Acciones | "Guardar Cambios" (rosa) + "Cerrar Sesión" (outline) |
| Footer | "Rafiki App v2.4.0 (Build 332)" |
| FAB | Botón de ayuda (?) |
