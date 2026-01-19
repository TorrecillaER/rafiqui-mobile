import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/collector_provider.dart';
import '../../models/collection_request.dart';
import '../../utils/app_theme.dart';
import '../../config/mock_users.dart';
import '../../widgets/modern_card.dart';
import 'collector_history_screen.dart';
import 'collector_scan_screen.dart';
import 'collector_profile_screen.dart';

class CollectorHomeScreen extends StatefulWidget {
  const CollectorHomeScreen({super.key});

  @override
  State<CollectorHomeScreen> createState() => _CollectorHomeScreenState();
}

class _CollectorHomeScreenState extends State<CollectorHomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Cargar datos al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CollectorProvider>().loadPendingRequests();
      // Usar ID real de MockUsers
      context.read<CollectorProvider>().loadMyRequests(MockUsers.collectorId);
    });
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
              if (_currentIndex == 0) _buildHeader(),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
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
                'Recolector',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Gestiona tus rutas',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.secondary),
            onPressed: () {
              context.read<CollectorProvider>().loadPendingRequests();
              context.read<CollectorProvider>().loadMyRequests(MockUsers.collectorId);
            },
          ),
        ],
      ),
    );
  }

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

  Widget _buildRoutesView() {
    return Consumer<CollectorProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(provider.error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    provider.clearError();
                    provider.loadPendingRequests();
                    provider.loadMyRequests(MockUsers.collectorId);
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await provider.loadPendingRequests();
            await provider.loadMyRequests(MockUsers.collectorId);
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              // Sección: Mis Recolecciones Activas
              if (provider.myRequests.isNotEmpty) ...[
                const Text(
                  'Mis Recolecciones',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 12),
                ...provider.myRequests.map((request) => _buildRequestCard(
                  request,
                  isAssigned: true,
                )),
                const SizedBox(height: 24),
              ],

              // Sección: Solicitudes Pendientes
              const Text(
                'Solicitudes Disponibles',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 12),
              
              if (provider.pendingRequests.isEmpty)
                ModernCard(
                  glassmorphism: true,
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox,
                        size: 48,
                        color: AppColors.textLight.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No hay solicitudes pendientes',
                        style: TextStyle(
                          color: AppColors.textLight.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...provider.pendingRequests.map((request) => _buildRequestCard(request)),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestCard(CollectionRequest request, {bool isAssigned = false}) {
    return ModernCard(
      glassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: _getStatusGradient(request.status),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  request.statusLabel,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.solar_power,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${request.estimatedCount}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.location_on,
                size: 16,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  request.fullAddress,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.person,
                size: 16,
                color: AppColors.textLight.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 8),
              Text(
                request.contactName,
                style: TextStyle(
                  color: AppColors.textLight.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.phone,
                size: 16,
                color: AppColors.textLight.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 8),
              Text(
                request.contactPhone,
                style: TextStyle(
                  color: AppColors.textLight.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (isAssigned)
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                text: 'Iniciar Recolección',
                icon: Icons.play_arrow,
                onPressed: () => _startCollection(request),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.secondary,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: OutlinedButton.icon(
                  onPressed: () => _assignRequest(request),
                  icon: const Icon(Icons.assignment_ind),
                  label: const Text('Asignarme'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: BorderSide.none,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Gradient _getStatusGradient(CollectionStatus status) {
    switch (status) {
      case CollectionStatus.pending:
        return AppGradients.warning;
      case CollectionStatus.assigned:
        return AppGradients.secondary;
      case CollectionStatus.inProgress:
        return AppGradients.primary;
      case CollectionStatus.completed:
        return AppGradients.success;
      case CollectionStatus.cancelled:
        return const LinearGradient(
          colors: [AppColors.error, AppColors.errorLight],
        );
    }
  }

  Future<void> _assignRequest(CollectionRequest request) async {
    final provider = context.read<CollectorProvider>();
    final success = await provider.assignToMe(request.id, MockUsers.collectorId);
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Solicitud asignada correctamente')),
      );
    }
  }

  Future<void> _startCollection(CollectionRequest request) async {
    final provider = context.read<CollectorProvider>();
    final success = await provider.startCollection(request.id);
    
    if (success && mounted) {
      // Navegar a pestaña de escaneo
      setState(() {
        _currentIndex = 2; // Pestaña de escaneo
      });
    }
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF102038).withValues(alpha: 0.95),
            const Color(0xFF102038),
          ],
        ),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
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
              color: isSelected ? AppColors.secondary : AppColors.textLight.withValues(alpha: 0.5),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.secondary : AppColors.textLight.withValues(alpha: 0.5),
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
