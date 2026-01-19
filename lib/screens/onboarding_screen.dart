import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../models/onboarding_item.dart';
import '../widgets/circular_illustration.dart';
import '../widgets/modern_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingItem> _items = [
    OnboardingItem(
      title: 'Economía',
      highlightedWord: 'Circular',
      description: 'Gestión integral del ciclo de vida de paneles solares para un futuro sostenible.',
      features: [
        OnboardingFeature(icon: Icons.loop, label: 'Ciclo de Vida'),
        OnboardingFeature(icon: Icons.eco, label: 'Sostenibilidad'),
      ],
      illustration: CircularIllustration(
        centerIcon: const Icon(Icons.recycling, size: 48, color: AppColors.primary),
        floatingIcons: [
          FloatingIcon(
            icon: Icons.solar_power,
            backgroundColor: AppColors.secondary,
            top: 0,
            right: 40,
          ),
          FloatingIcon(
            icon: Icons.nature_people,
            backgroundColor: AppColors.warning,
            bottom: 20,
            left: 20,
          ),
        ],
      ),
    ),
    OnboardingItem(
      title: 'Primera',
      highlightedWord: 'Milla',
      description: 'Logística eficiente de recolección con optimización de rutas y rastreo en tiempo real.',
      features: [
        OnboardingFeature(icon: Icons.map, label: 'Rutas Óptimas'),
        OnboardingFeature(icon: Icons.local_shipping, label: 'Recolección'),
      ],
      illustration: CircularIllustration(
        centerIcon: const Icon(Icons.local_shipping, size: 48, color: AppColors.primary),
        floatingIcons: [
          FloatingIcon(
            icon: Icons.location_on,
            backgroundColor: AppColors.error,
            top: 10,
            left: 30,
          ),
          FloatingIcon(
            icon: Icons.access_time,
            backgroundColor: AppColors.success,
            bottom: 30,
            right: 20,
          ),
        ],
      ),
    ),
    OnboardingItem(
      title: 'Triage',
      highlightedWord: 'Inteligente',
      description: 'Clasificación automatizada para determinar el mejor destino: Reuso, Reciclaje o Arte.',
      features: [
        OnboardingFeature(icon: Icons.psychology, label: 'IA Triage'),
        OnboardingFeature(icon: Icons.category, label: 'Clasificación'),
      ],
      illustration: CircularIllustration(
        centerIcon: const Icon(Icons.auto_awesome, size: 48, color: AppColors.primary),
        floatingIcons: [
          FloatingIcon(
            icon: Icons.build,
            backgroundColor: AppColors.secondary,
            top: 20,
            right: 30,
          ),
          FloatingIcon(
            icon: Icons.palette,
            backgroundColor: AppColors.warning,
            bottom: 10,
            left: 40,
          ),
        ],
      ),
    ),
  ];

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
            //R  const SizedBox(height: 8),
              _buildLogo(),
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
              _buildBottomControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
           
            padding: const EdgeInsets.all(8),
            child: Image.network(
              'https://res.cloudinary.com/dszhbfyki/image/upload/v1768530966/logo-removebg-preview.png',
              fit: BoxFit.contain,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.eco, color: AppColors.primary);
              },
            ),
          ),
          //const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingItem item) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          //const SizedBox(height: 16),
          item.illustration,
          const Spacer(),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textLight,
              ),
              children: [
                TextSpan(text: '${item.title} '),
                TextSpan(
                  text: item.highlightedWord,
                  style: const TextStyle(color: AppColors.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            item.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textLight.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: item.features.map((feature) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.primaryGlow,
                      ),
                      child: Icon(
                        feature.icon,
                        color: AppColors.textLight,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      feature.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Page indicators
          Row(
            children: List.generate(
              _items.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(right: 8),
                height: 8,
                width: _currentPage == index ? 24 : 8,
                decoration: BoxDecoration(
                  gradient: _currentPage == index ? AppGradients.primary : null,
                  color: _currentPage == index ? null : Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          // Next/Start button
          GradientButton(
            text: _currentPage == _items.length - 1 ? 'Empezar' : 'Siguiente',
            icon: _currentPage == _items.length - 1 ? Icons.check : Icons.arrow_forward,
            onPressed: () {
              if (_currentPage < _items.length - 1) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              } else {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
    );
  }
}
