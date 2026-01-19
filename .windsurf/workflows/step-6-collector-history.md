---
description: Crear pantalla de historial de recolecciones para Recolector
---

# Crear Pantalla de Historial de Recolecciones

Este workflow implementa la pantalla de historial de recolecciones con filtros, búsqueda y agrupación por mes.

## Contexto

La pantalla de historial muestra:
- Header con título "Historial" y subtítulo "REGISTRO DE RUTAS"
- Barra de búsqueda
- Filtros: TODOS, COMPLETADOS, EN PLANTA
- Agrupación por mes (OCTUBRE 2023, SEPTIEMBRE 2023, etc.)
- Cards de lotes con estado, detalles y acciones
- Botón "CARGAR MESES ANTERIORES"

## Pasos

### 1. Crear modelo de historial de recolección

Crear archivo `lib/models/collection_history.dart`:

```dart
import 'package:flutter/material.dart';

enum CollectionStatus {
  completed,   // COMPLETADO
  inPlant,     // EN PLANTA
  incident,    // INCIDENCIA
}

extension CollectionStatusExtension on CollectionStatus {
  String get displayName {
    switch (this) {
      case CollectionStatus.completed:
        return 'COMPLETADO';
      case CollectionStatus.inPlant:
        return 'EN PLANTA';
      case CollectionStatus.incident:
        return 'INCIDENCIA';
    }
  }

  Color get color {
    switch (this) {
      case CollectionStatus.completed:
        return const Color(0xFF10B981); // Green
      case CollectionStatus.inPlant:
        return const Color(0xFF3B82F6); // Blue
      case CollectionStatus.incident:
        return const Color(0xFFEF4444); // Red
    }
  }

  Color get backgroundColor {
    switch (this) {
      case CollectionStatus.completed:
        return const Color(0xFF10B981).withOpacity(0.1);
      case CollectionStatus.inPlant:
        return const Color(0xFF3B82F6).withOpacity(0.1);
      case CollectionStatus.incident:
        return const Color(0xFFEF4444).withOpacity(0.1);
    }
  }
}

class CollectionHistory {
  final String id;
  final String lotId;
  final String location;
  final String panelInfo;
  final String resultInfo;
  final CollectionStatus status;
  final DateTime date;
  final bool hasIncidentReport;

  CollectionHistory({
    required this.id,
    required this.lotId,
    required this.location,
    required this.panelInfo,
    required this.resultInfo,
    required this.status,
    required this.date,
    this.hasIncidentReport = false,
  });

  String get formattedDate {
    final months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  String get monthYear {
    final months = [
      'ENERO', 'FEBRERO', 'MARZO', 'ABRIL', 'MAYO', 'JUNIO',
      'JULIO', 'AGOSTO', 'SEPTIEMBRE', 'OCTUBRE', 'NOVIEMBRE', 'DICIEMBRE'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
```

### 2. Crear pantalla de historial

Crear archivo `lib/screens/collector/collector_history_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/collection_history.dart';

enum HistoryFilter { all, completed, inPlant }

class CollectorHistoryScreen extends StatefulWidget {
  const CollectorHistoryScreen({super.key});

  @override
  State<CollectorHistoryScreen> createState() => _CollectorHistoryScreenState();
}

class _CollectorHistoryScreenState extends State<CollectorHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  HistoryFilter _selectedFilter = HistoryFilter.all;
  bool _isLoading = false;

  // Mock data
  final List<CollectionHistory> _allHistory = [
    CollectionHistory(
      id: '1',
      lotId: 'RFK-8902',
      location: 'Parque Industrial Santa Catarina',
      panelInfo: '850 Paneles • 12 Toneladas',
      resultInfo: 'Verificado en planta',
      status: CollectionStatus.completed,
      date: DateTime(2023, 10, 24),
    ),
    CollectionHistory(
      id: '2',
      lotId: 'RFK-8894',
      location: 'Granja Solar Del Norte',
      panelInfo: '1200 Paneles • 18 Toneladas',
      resultInfo: 'Reciclaje finalizado',
      status: CollectionStatus.completed,
      date: DateTime(2023, 10, 21),
    ),
    CollectionHistory(
      id: '3',
      lotId: 'RFK-8750',
      location: 'Residencial Las Lomas',
      panelInfo: '45 Paneles • Daño físico severo',
      resultInfo: 'Reporte de daños',
      status: CollectionStatus.incident,
      date: DateTime(2023, 9, 28),
      hasIncidentReport: true,
    ),
    CollectionHistory(
      id: '4',
      lotId: 'RFK-8712',
      location: 'Manufactura Global S.A.',
      panelInfo: '300 Paneles • 5 Toneladas',
      resultInfo: 'Verificado en planta',
      status: CollectionStatus.completed,
      date: DateTime(2023, 9, 15),
    ),
  ];

  List<CollectionHistory> get _filteredHistory {
    var filtered = _allHistory;

    // Apply search filter
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((item) =>
        item.lotId.toLowerCase().contains(query) ||
        item.location.toLowerCase().contains(query)
      ).toList();
    }

    // Apply status filter
    switch (_selectedFilter) {
      case HistoryFilter.completed:
        filtered = filtered.where((item) => 
          item.status == CollectionStatus.completed
        ).toList();
        break;
      case HistoryFilter.inPlant:
        filtered = filtered.where((item) => 
          item.status == CollectionStatus.inPlant
        ).toList();
        break;
      case HistoryFilter.all:
        break;
    }

    return filtered;
  }

  Map<String, List<CollectionHistory>> get _groupedHistory {
    final grouped = <String, List<CollectionHistory>>{};
    for (final item in _filteredHistory) {
      final key = item.monthYear;
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(item);
    }
    return grouped;
  }

  Future<void> _loadMoreHistory() async {
    setState(() => _isLoading = true);
    
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    
    // TODO: Load more data from API
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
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
                    _buildSearchBar(),
                    const SizedBox(height: 16),
                    _buildFilters(),
                    const SizedBox(height: 24),
                    _buildHistoryList(),
                    const SizedBox(height: 16),
                    _buildLoadMoreButton(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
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
                  'Historial',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'REGISTRO DE RUTAS',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          // Filter icon
          IconButton(
            onPressed: () {
              // TODO: Show advanced filters
            },
            icon: Icon(
              Icons.tune,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Buscar lote, donante o ID...',
          hintStyle: TextStyle(color: Colors.grey.shade500),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        _buildFilterChip(HistoryFilter.all, 'TODOS'),
        const SizedBox(width: 8),
        _buildFilterChip(HistoryFilter.completed, 'COMPLETADOS'),
        const SizedBox(width: 8),
        _buildFilterChip(HistoryFilter.inPlant, 'EN PLANTA'),
      ],
    );
  }

  Widget _buildFilterChip(HistoryFilter filter, String label) {
    final isSelected = _selectedFilter == filter;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.oxfordBlue : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    final grouped = _groupedHistory;
    
    if (grouped.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(
                Icons.history,
                size: 64,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'No hay registros',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month header
            Padding(
              padding: const EdgeInsets.only(bottom: 12, top: 8),
              child: Text(
                entry.key,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            // History cards
            ...entry.value.map((item) => _buildHistoryCard(item)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildHistoryCard(CollectionHistory item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with status and date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.status.backgroundColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.status.displayName,
                  style: TextStyle(
                    color: item.status.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              // Date
              Text(
                item.formattedDate,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Lot ID
          Text(
            'Lote #${item.lotId}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          // Location
          _buildDetailRow(Icons.location_city, item.location),
          const SizedBox(height: 8),
          // Panel info
          _buildDetailRow(Icons.solar_power, item.panelInfo),
          const SizedBox(height: 12),
          // Result row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    item.status == CollectionStatus.incident
                        ? Icons.warning_amber
                        : Icons.check_circle,
                    size: 16,
                    color: item.status == CollectionStatus.incident
                        ? AppColors.error
                        : AppColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.resultInfo,
                    style: TextStyle(
                      color: item.status == CollectionStatus.incident
                          ? AppColors.error
                          : Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              // Action button
              TextButton(
                onPressed: () {
                  // TODO: Navigate to detail or report
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  children: [
                    Text(
                      item.hasIncidentReport ? 'VER REPORTE' : 'DETALLE',
                      style: TextStyle(
                        color: item.hasIncidentReport 
                            ? AppColors.primary 
                            : AppColors.secondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: item.hasIncidentReport 
                          ? AppColors.primary 
                          : AppColors.secondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade400),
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

  Widget _buildLoadMoreButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _isLoading ? null : _loadMoreHistory,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.grey.shade600,
          side: BorderSide(color: Colors.grey.shade300),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadius3xl),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text(
                'CARGAR MESES ANTERIORES',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
```

### 3. Integrar en collector_home_screen.dart

Actualizar el método `_buildBody()` en `lib/screens/collector/collector_home_screen.dart`:

```dart
// Importar al inicio del archivo
import 'collector_history_screen.dart';

// En el método _buildBody(), cambiar case 1:
Widget _buildBody() {
  switch (_currentIndex) {
    case 0:
      return _buildRoutesView();
    case 1:
      return const CollectorHistoryScreen();
    case 2:
      return _buildScanView();
    case 3:
      return _buildProfileView();
    default:
      return _buildRoutesView();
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
│   └── collection_history.dart          # Modelo de historial
└── screens/
    └── collector/
        ├── collector_home_screen.dart   # Actualizado
        └── collector_history_screen.dart # Nueva pantalla
```

## Verificación Final

- [ ] `collection_history.dart` creado con modelo y enum de estados
- [ ] `collector_history_screen.dart` creado con todos los elementos
- [ ] `collector_home_screen.dart` actualizado para usar la nueva pantalla
- [ ] Barra de búsqueda funciona
- [ ] Filtros (TODOS, COMPLETADOS, EN PLANTA) funcionan
- [ ] Agrupación por mes funciona
- [ ] Cards muestran estado con colores correctos
- [ ] Botón "CARGAR MESES ANTERIORES" funciona
- [ ] App compila sin errores

## Elementos de la Pantalla

| Elemento | Descripción |
|----------|-------------|
| Header | Logo "R" + "Historial" + "REGISTRO DE RUTAS" + icono filtro |
| Búsqueda | Input con placeholder "Buscar lote, donante o ID..." |
| Filtros | 3 chips: TODOS (activo), COMPLETADOS, EN PLANTA |
| Agrupación | Headers de mes: "OCTUBRE 2023", "SEPTIEMBRE 2023" |
| Cards | Status badge, fecha, Lote ID, ubicación, paneles, resultado |
| Estados | COMPLETADO (verde), EN PLANTA (azul), INCIDENCIA (rojo) |
| Acciones | "DETALLE >" o "VER REPORTE >" según estado |
