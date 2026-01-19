---
description: Crear pantalla Home motivadora para Inspector con resumen de impacto
---

# Crear Pantalla Home del Inspector

Este workflow implementa la pantalla principal del Inspector con un resumen motivador del impacto de su trabajo.

## Contexto

La pantalla Home del Inspector muestra:
- Header con turno actual y fecha
- Saludo personalizado con nombre del inspector
- Overview de paneles: Reciclaje, Reutilización, Arte
- Card de impacto real con mensaje motivador
- Últimas inspecciones realizadas
- Footer con 3 tabs: Home, Inspeccionar, Perfil

## Cambios Requeridos

1. Modificar el footer de 3 tabs (quitar Historial, agregar Perfil)
2. Crear pantalla Home con contenido motivador
3. Integrar con el flujo existente

## Pasos

### 1. Crear modelo de estadísticas del inspector

Crear archivo `lib/models/inspector_stats.dart`:

```dart
import 'package:flutter/material.dart';

enum InspectionResult {
  recycling,    // Reciclaje
  reuse,        // Reutilización/Reuso
  art,          // Arte/Potencial Artístico
}

extension InspectionResultExtension on InspectionResult {
  String get displayName {
    switch (this) {
      case InspectionResult.recycling:
        return 'RECICLAJE';
      case InspectionResult.reuse:
        return 'REUTILIZACIÓN';
      case InspectionResult.art:
        return 'ARTE';
    }
  }

  String get shortName {
    switch (this) {
      case InspectionResult.recycling:
        return 'Reciclaje';
      case InspectionResult.reuse:
        return 'Reuso Directo';
      case InspectionResult.art:
        return 'Potencial Artístico';
    }
  }

  Color get color {
    switch (this) {
      case InspectionResult.recycling:
        return const Color(0xFF93E1D8); // Tiffany Blue
      case InspectionResult.reuse:
        return const Color(0xFF10B981); // Green
      case InspectionResult.art:
        return const Color(0xFFE6086A); // Primary Pink
    }
  }

  IconData get icon {
    switch (this) {
      case InspectionResult.recycling:
        return Icons.recycling;
      case InspectionResult.reuse:
        return Icons.autorenew;
      case InspectionResult.art:
        return Icons.palette;
    }
  }
}

class InspectorStats {
  final int recyclingCount;
  final int reuseCount;
  final int artCount;
  final double monthlyGoalProgress;
  final String impactMessage;
  final String impactHighlight;

  InspectorStats({
    required this.recyclingCount,
    required this.reuseCount,
    required this.artCount,
    required this.monthlyGoalProgress,
    required this.impactMessage,
    required this.impactHighlight,
  });

  int get totalInspected => recyclingCount + reuseCount + artCount;
}

enum RecentInspectionStatus {
  approved,   // Aprobado
  rejected,   // Rechazado
  inReview,   // En Revisión
}

extension RecentInspectionStatusExtension on RecentInspectionStatus {
  String get displayName {
    switch (this) {
      case RecentInspectionStatus.approved:
        return 'APROBADO';
      case RecentInspectionStatus.rejected:
        return 'RECHAZADO';
      case RecentInspectionStatus.inReview:
        return 'EN REVISIÓN';
    }
  }

  Color get color {
    switch (this) {
      case RecentInspectionStatus.approved:
        return const Color(0xFF10B981);
      case RecentInspectionStatus.rejected:
        return const Color(0xFFEF4444);
      case RecentInspectionStatus.inReview:
        return const Color(0xFFF59E0B);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case RecentInspectionStatus.approved:
        return const Color(0xFF10B981).withOpacity(0.1);
      case RecentInspectionStatus.rejected:
        return const Color(0xFFEF4444).withOpacity(0.1);
      case RecentInspectionStatus.inReview:
        return const Color(0xFFF59E0B).withOpacity(0.1);
    }
  }

  IconData get icon {
    switch (this) {
      case RecentInspectionStatus.approved:
        return Icons.check_circle;
      case RecentInspectionStatus.rejected:
        return Icons.cancel;
      case RecentInspectionStatus.inReview:
        return Icons.pending;
    }
  }
}

class RecentInspection {
  final String id;
  final String panelType;
  final RecentInspectionStatus status;
  final DateTime inspectedAt;

  RecentInspection({
    required this.id,
    required this.panelType,
    required this.status,
    required this.inspectedAt,
  });

  String get formattedTime {
    final hour = inspectedAt.hour;
    final minute = inspectedAt.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
```

### 2. Crear pantalla Home del Inspector

Crear archivo `lib/screens/inspector/inspector_dashboard_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/inspector_stats.dart';

class InspectorDashboardScreen extends StatefulWidget {
  const InspectorDashboardScreen({super.key});

  @override
  State<InspectorDashboardScreen> createState() => _InspectorDashboardScreenState();
}

class _InspectorDashboardScreenState extends State<InspectorDashboardScreen> {
  // Mock data
  final String _userName = 'Inspector Mateo';
  final String _stationId = '#04';
  final String _currentShift = 'TURNO MAÑANA';
  
  final InspectorStats _stats = InspectorStats(
    recyclingCount: 124,
    reuseCount: 45,
    artCount: 12,
    monthlyGoalProgress: 0.75,
    impactHighlight: '2 toneladas',
    impactMessage: 'de vidrio recuperado han sido donadas para generar cemento en zonas vulnerables.',
  );

  final List<RecentInspection> _recentInspections = [
    RecentInspection(
      id: 'ID-4920',
      panelType: 'Panel Solar Mono-Si',
      status: RecentInspectionStatus.approved,
      inspectedAt: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    RecentInspection(
      id: 'ID-4919',
      panelType: 'Panel Solar Poly-Si',
      status: RecentInspectionStatus.rejected,
      inspectedAt: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    RecentInspection(
      id: 'ID-4918',
      panelType: 'Batería Litio',
      status: RecentInspectionStatus.inReview,
      inspectedAt: DateTime.now().subtract(const Duration(minutes: 45)),
    ),
  ];

  String get _currentDate {
    final months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildGreeting(),
                    const SizedBox(height: 24),
                    _buildOverviewSection(),
                    const SizedBox(height: 24),
                    _buildImpactCard(),
                    const SizedBox(height: 24),
                    _buildRecentInspections(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.recycling,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Rafiki',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          // Shift info
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _currentShift,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              Text(
                _currentDate,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            children: [
              const TextSpan(text: 'Hola, '),
              TextSpan(
                text: _userName,
                style: const TextStyle(color: AppColors.secondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Resumen de estación de triaje $_stationId',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'OVERVIEW PANELES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
                letterSpacing: 0.5,
              ),
            ),
            Icon(
              Icons.info_outline,
              size: 18,
              color: AppColors.secondary,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildStatCard(
          InspectionResult.recycling,
          _stats.recyclingCount,
        ),
        const SizedBox(height: 12),
        _buildStatCard(
          InspectionResult.reuse,
          _stats.reuseCount,
        ),
        const SizedBox(height: 12),
        _buildStatCard(
          InspectionResult.art,
          _stats.artCount,
        ),
      ],
    );
  }

  Widget _buildStatCard(InspectionResult result, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: result.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              result.icon,
              color: result.color,
              size: 24,
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                result.displayName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImpactCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TRAZABILIDAD & IMPACTO',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.oxfordBlue,
                AppColors.oxfordBlue.withOpacity(0.85),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.eco,
                      color: AppColors.secondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'IMPACTO REAL',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(
                      text: _stats.impactHighlight,
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(text: ' ${_stats.impactMessage}'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Progress bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'META MENSUAL',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white60,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    '${(_stats.monthlyGoalProgress * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _stats.monthlyGoalProgress,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Motivational message
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                color: AppColors.secondary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '¡Tu trabajo está transformando residuos en recursos valiosos para la comunidad!',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.oxfordBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentInspections() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ÚLTIMAS INSPECCIONES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
                letterSpacing: 0.5,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: View all inspections
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'VER TODO',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._recentInspections.map((inspection) => _buildInspectionItem(inspection)),
      ],
    );
  }

  Widget _buildInspectionItem(RecentInspection inspection) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Status icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: inspection.status.backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              inspection.status.icon,
              color: inspection.status.color,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inspection.id,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  inspection.panelType,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          // Status badge and time
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: inspection.status.backgroundColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  inspection.status.displayName,
                  style: TextStyle(
                    color: inspection.status.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                inspection.formattedTime,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

### 3. Actualizar inspector_home_screen.dart con nuevo footer

Reemplazar completamente `lib/screens/inspector/inspector_home_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import 'inspector_dashboard_screen.dart';
import 'inspector_scan_screen.dart';
import '../collector/collector_profile_screen.dart';

class InspectorHomeScreen extends StatefulWidget {
  const InspectorHomeScreen({super.key});

  @override
  State<InspectorHomeScreen> createState() => _InspectorHomeScreenState();
}

class _InspectorHomeScreenState extends State<InspectorHomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _currentIndex != 1 ? FloatingActionButton(
        onPressed: () {
          // Open chat/support
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.chat_bubble, color: Colors.white),
      ) : null,
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return const InspectorDashboardScreen();
      case 1:
        return const InspectorScanScreen();
      case 2:
        return const CollectorProfileScreen(); // Reutilizar perfil
      default:
        return const InspectorDashboardScreen();
    }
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_outlined, Icons.home, 'Inicio'),
              _buildNavItem(1, Icons.qr_code_scanner_outlined, Icons.qr_code_scanner, 'Inspeccionar', isCenter: true),
              _buildNavItem(2, Icons.person_outline, Icons.person, 'Perfil'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label, {bool isCenter = false}) {
    final isSelected = _currentIndex == index;
    
    if (isCenter) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.secondary : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? AppColors.oxfordBlue : Colors.grey.shade400,
                size: 24,
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.oxfordBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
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
              isSelected ? activeIcon : icon,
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

// turbo
### 4. Verificar compilación

```bash
flutter analyze
```

## Estructura de Archivos

```
lib/
├── models/
│   └── inspector_stats.dart                    # Estadísticas e inspecciones
└── screens/
    └── inspector/
        ├── inspector_home_screen.dart          # Actualizado con 3 tabs
        └── inspector_dashboard_screen.dart     # Nueva pantalla Home
```

## Verificación Final

- [ ] `inspector_stats.dart` creado con modelos
- [ ] `inspector_dashboard_screen.dart` creado con contenido motivador
- [ ] `inspector_home_screen.dart` actualizado con 3 tabs (Home, Inspeccionar, Perfil)
- [ ] Header muestra turno y fecha
- [ ] Saludo personalizado funciona
- [ ] Overview de paneles muestra 3 categorías
- [ ] Card de impacto con mensaje motivador
- [ ] Barra de progreso de meta mensual
- [ ] Lista de últimas inspecciones
- [ ] Footer tiene 3 opciones correctas
- [ ] Tab Perfil reutiliza `CollectorProfileScreen`
- [ ] App compila sin errores

## Elementos de la Pantalla

| Sección | Elementos |
|---------|-----------|
| Header | Logo Rafiki + TURNO MAÑANA + fecha + avatar |
| Saludo | "Hola, Inspector Mateo" + estación de triaje |
| Overview | 3 cards: Reciclaje (124), Reutilización (45), Arte (12) |
| Impacto | Card oscura con mensaje + META MENSUAL 75% |
| Motivación | "¡Tu trabajo está transformando residuos..." |
| Inspecciones | Lista con status: APROBADO, RECHAZADO, EN REVISIÓN |
| Footer | Home, Inspeccionar (centro destacado), Perfil |
