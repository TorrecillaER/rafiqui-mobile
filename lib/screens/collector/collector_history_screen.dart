import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../models/collection_history.dart';
import '../../services/collector_history_service.dart';
import '../../config/mock_users.dart';

enum HistoryFilter { all, assigned, completed, inPlant }

class CollectorHistoryScreen extends StatefulWidget {
  const CollectorHistoryScreen({super.key});

  @override
  State<CollectorHistoryScreen> createState() => _CollectorHistoryScreenState();
}

class _CollectorHistoryScreenState extends State<CollectorHistoryScreen> {
  HistoryFilter _selectedFilter = HistoryFilter.all;
  bool _isLoading = true;
  String? _error;
  List<CollectionHistory> _allHistory = [];
  final _historyService = CollectorHistoryService();

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final response = await _historyService.getHistory(
      collectorId: MockUsers.collectorId,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.success && response.data != null) {
          _allHistory = response.data!;
        } else {
          _error = response.error ?? 'Error al cargar historial';
        }
      });
    }
  }

  List<CollectionHistory> get _filteredHistory {
    var filtered = _allHistory;

    // Apply status filter
    switch (_selectedFilter) {
      case HistoryFilter.assigned:
        filtered = filtered.where((item) => 
          item.status == CollectionStatus.assigned || item.status == CollectionStatus.inProgress
        ).toList();
        break;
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
    await _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.dark,
        ),
        child: SafeArea(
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
                      _buildFilters(),
                      const SizedBox(height: 24),
                      if (_error != null)
                        _buildErrorWidget()
                      else if (_isLoading && _allHistory.isEmpty)
                        _buildLoadingWidget()
                      else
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
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Historial',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Registro de rutas',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.tune, color: AppColors.secondary),
            onPressed: () {
              // TODO: Show advanced filters
            },
          ),
        ],
      ),
    );
  }


  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(HistoryFilter.all, 'TODOS'),
          const SizedBox(width: 8),
          _buildFilterChip(HistoryFilter.assigned, 'ASIGNADAS'),
          const SizedBox(width: 8),
          _buildFilterChip(HistoryFilter.completed, 'COMPLETADOS'),
          const SizedBox(width: 8),
          _buildFilterChip(HistoryFilter.inPlant, 'EN PLANTA'),
        ],
      ),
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
          gradient: isSelected ? AppGradients.primary : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.textLight : AppColors.textLight.withValues(alpha: 0.6),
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
                color: AppColors.textLight.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No hay registros',
                style: TextStyle(
                  color: AppColors.textLight.withValues(alpha: 0.6),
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
                  color: AppColors.textLight.withValues(alpha: 0.5),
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
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: AppShadows.medium,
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
                  color: AppColors.textLight.withValues(alpha: 0.6),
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
              color: AppColors.textLight,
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
                        : item.status == CollectionStatus.assigned
                            ? Icons.schedule
                            : item.status == CollectionStatus.inProgress
                                ? Icons.local_shipping
                                : Icons.check_circle,
                    size: 16,
                    color: item.status == CollectionStatus.incident
                        ? AppColors.error
                        : item.status == CollectionStatus.assigned || item.status == CollectionStatus.inProgress
                            ? item.status.color
                            : AppColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.resultInfo,
                    style: TextStyle(
                      color: item.status == CollectionStatus.incident
                          ? AppColors.error
                          : AppColors.textLight.withValues(alpha: 0.8),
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
        Icon(icon, size: 16, color: AppColors.textLight.withValues(alpha: 0.6)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.textLight.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingWidget() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(48.0),
        child: CircularProgressIndicator(color: AppColors.secondary),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Error desconocido',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textLight.withValues(alpha: 0.8),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                gradient: AppGradients.primary,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: ElevatedButton.icon(
                onPressed: _loadHistory,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppColors.textLight,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.secondary,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: OutlinedButton(
          onPressed: _isLoading ? null : _loadMoreHistory,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.secondary,
            side: BorderSide.none,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.secondary),
                )
              : const Text(
                  'CARGAR MESES ANTERIORES',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    );
  }

}
