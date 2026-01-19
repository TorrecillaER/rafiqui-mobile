---
description: Modernizar estilos de la app mobile con gradientes y diseño limpio como la web
---

# Step 17: Modernizar Estilos de la App Mobile

Este workflow actualiza los estilos globales de la aplicación Flutter para que tenga un diseño más moderno, limpio y consistente con la aplicación web de Rafiqui.

## Paleta de Colores (basada en la web)

Los colores principales son:
- **Primary (Razzmatazz)**: `#E6086A` - Rosa/magenta vibrante para CTAs
- **Secondary (Tiffany Blue)**: `#93E1D8` - Turquesa para acentos
- **Background Dark (Oxford Blue)**: `#102038` - Azul oscuro para fondos dark mode
- **Background Light**: `#FFFFFF` - Blanco para fondos claros
- **Success**: `#10B981` - Verde esmeralda
- **Warning**: `#F59E0B` - Naranja ámbar
- **Error**: `#EF4444` - Rojo

## Gradientes Principales

```dart
// Gradiente primario para botones principales
static const LinearGradient primaryGradient = LinearGradient(
  colors: [Color(0xFFE6086A), Color(0xFFFF4D94)],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);

// Gradiente secundario para fondos oscuros
static const LinearGradient darkGradient = LinearGradient(
  colors: [Color(0xFF102038), Color(0xFF1A3050)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// Gradiente de éxito
static const LinearGradient successGradient = LinearGradient(
  colors: [Color(0xFF10B981), Color(0xFF34D399)],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);
```

---

## Paso 1: Actualizar `app_theme.dart` con gradientes y estilos modernos

Reemplazar el contenido de `lib/utils/app_theme.dart`:

```dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFFE6086A);
  static const Color primaryLight = Color(0xFFFF4D94);
  static const Color secondary = Color(0xFF93E1D8);
  static const Color secondaryDark = Color(0xFF5BC0B5);
  
  // Background colors
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color backgroundDark = Color(0xFF102038);
  static const Color oxfordBlue = Color(0xFF102038);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1A3050);
  
  // Text colors
  static const Color textPrimary = Color(0xFF102038);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF94A3B8);
  
  // Accent colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171);
  
  // Neutral
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);
}

class AppGradients {
  // Primary gradient for main CTAs
  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.primary, AppColors.primaryLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  // Dark background gradient
  static const LinearGradient dark = LinearGradient(
    colors: [AppColors.backgroundDark, AppColors.cardDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // Success gradient
  static const LinearGradient success = LinearGradient(
    colors: [AppColors.success, AppColors.successLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  // Secondary/Teal gradient
  static const LinearGradient secondary = LinearGradient(
    colors: [AppColors.secondaryDark, AppColors.secondary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  // Warning gradient
  static const LinearGradient warning = LinearGradient(
    colors: [AppColors.warning, AppColors.warningLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  // Card subtle gradient
  static const LinearGradient cardSubtle = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFC)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppShadows {
  static List<BoxShadow> get small => [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> get medium => [
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get large => [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> get primaryGlow => [
    BoxShadow(
      color: AppColors.primary.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}

class AppTheme {
  static const String fontFamily = 'Montserrat';
  
  // Border radius
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radius2xl = 32.0;
  static const double radiusFull = 100.0;
  
  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacing2xl = 48.0;
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.backgroundLight,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.backgroundLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textLight,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusFull),
          ),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: const TextStyle(
          color: AppColors.textMuted,
          fontFamily: fontFamily,
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontFamily: fontFamily,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cardLight,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
          letterSpacing: -0.5,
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
        headlineSmall: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          color: AppColors.textMuted,
        ),
        labelLarge: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        labelMedium: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
```

---

## Paso 2: Crear widgets reutilizables modernos

Crear archivo `lib/widgets/gradient_button.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Gradient? gradient;
  final double? width;
  final EdgeInsets? padding;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.gradient,
    this.width,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        gradient: onPressed != null ? (gradient ?? AppGradients.primary) : null,
        color: onPressed == null ? AppColors.textMuted : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        boxShadow: onPressed != null ? AppShadows.primaryGlow : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          child: Padding(
            padding: padding ?? const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            child: isLoading
                ? const Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (icon != null) ...[
                        const SizedBox(width: 8),
                        Icon(icon, color: Colors.white, size: 20),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class GradientOutlineButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Gradient? gradient;
  final double? width;

  const GradientOutlineButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.gradient,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, color: AppColors.primary, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## Paso 3: Crear widget de tarjeta moderna

Crear archivo `lib/widgets/modern_card.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? backgroundColor;
  final List<BoxShadow>? boxShadow;
  final double? borderRadius;

  const ModernCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.gradient,
    this.backgroundColor,
    this.boxShadow,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? (backgroundColor ?? AppColors.cardLight) : null,
        borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusLg),
        boxShadow: boxShadow ?? AppShadows.small,
        border: gradient == null
            ? Border.all(color: AppColors.border.withOpacity(0.5))
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusLg),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GradientCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Gradient gradient;

  const GradientCard({
    super.key,
    required this.child,
    required this.gradient,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppShadows.medium,
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}
```

---

## Paso 4: Crear widget de badge/chip moderno

Crear archivo `lib/widgets/status_badge.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

enum BadgeVariant { success, warning, error, info, neutral }

class StatusBadge extends StatelessWidget {
  final String text;
  final BadgeVariant variant;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.text,
    this.variant = BadgeVariant.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: _getTextColor()),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: _getTextColor(),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (variant) {
      case BadgeVariant.success:
        return AppColors.success.withOpacity(0.1);
      case BadgeVariant.warning:
        return AppColors.warning.withOpacity(0.1);
      case BadgeVariant.error:
        return AppColors.error.withOpacity(0.1);
      case BadgeVariant.info:
        return AppColors.secondary.withOpacity(0.2);
      case BadgeVariant.neutral:
        return AppColors.textMuted.withOpacity(0.1);
    }
  }

  Color _getTextColor() {
    switch (variant) {
      case BadgeVariant.success:
        return AppColors.success;
      case BadgeVariant.warning:
        return AppColors.warning;
      case BadgeVariant.error:
        return AppColors.error;
      case BadgeVariant.info:
        return AppColors.secondaryDark;
      case BadgeVariant.neutral:
        return AppColors.textSecondary;
    }
  }
}
```

---

## Paso 5: Crear bottom navigation bar moderno

Crear archivo `lib/widgets/modern_bottom_nav.dart`:

```dart
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class ModernBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<ModernNavItem> items;

  const ModernBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardLight,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = currentIndex == index;

              return GestureDetector(
                onTap: () => onTap(index),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isSelected ? 20 : 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppGradients.primary : null,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        color: isSelected ? Colors.white : AppColors.textMuted,
                        size: 22,
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Text(
                          item.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class ModernNavItem {
  final IconData icon;
  final String label;

  const ModernNavItem({
    required this.icon,
    required this.label,
  });
}
```

---

## Paso 6: Actualizar pantallas existentes

### 6.1 Actualizar exports en widgets

Agregar en `lib/widgets/` un archivo `widgets.dart` para exportar todos los widgets:

```dart
export 'gradient_button.dart';
export 'modern_card.dart';
export 'status_badge.dart';
export 'modern_bottom_nav.dart';
export 'rafiki_logo.dart';
export 'custom_text_field.dart';
export 'circular_illustration.dart';
```

### 6.2 Ejemplo de uso en pantallas

Al crear o modificar pantallas, usar los nuevos widgets:

```dart
// En lugar de ElevatedButton, usar:
GradientButton(
  text: 'INICIAR SESIÓN',
  icon: Icons.login,
  onPressed: _handleLogin,
  isLoading: _isLoading,
)

// En lugar de Card, usar:
ModernCard(
  child: Column(...),
  onTap: () => _handleTap(),
)

// Para badges de estado:
StatusBadge(
  text: 'Pendiente',
  variant: BadgeVariant.warning,
  icon: Icons.schedule,
)

// Para navegación inferior:
ModernBottomNav(
  currentIndex: _currentIndex,
  onTap: (index) => setState(() => _currentIndex = index),
  items: [
    ModernNavItem(icon: Icons.home, label: 'Home'),
    ModernNavItem(icon: Icons.qr_code_scanner, label: 'Escanear'),
    ModernNavItem(icon: Icons.person, label: 'Perfil'),
  ],
)
```

---

## Reglas de Estilo para Nuevas Pantallas

1. **Fondo**: Usar `AppColors.backgroundLight` (#F8FAFC) para fondos principales
2. **Tarjetas**: Usar `ModernCard` con sombras sutiles y bordes redondeados de 16px
3. **Botones principales**: Usar `GradientButton` con gradiente primario rosa
4. **Botones secundarios**: Usar `GradientOutlineButton` con borde rosa
5. **Espaciado**: Usar constantes de `AppTheme` (spacingSm, spacingMd, spacingLg, etc.)
6. **Tipografía**: Usar estilos del tema (`Theme.of(context).textTheme`)
7. **Iconos**: Usar iconos de Material Design con colores del tema
8. **Estados**: Usar `StatusBadge` para mostrar estados con colores semánticos
9. **Navegación**: Usar `ModernBottomNav` para navegación inferior con efecto de gradiente
10. **Sombras**: Usar `AppShadows` para consistencia en elevaciones

---

## Verificación

// turbo
1. Ejecutar la app y verificar que los estilos se aplican correctamente:
```bash
cd /Users/aaronisraeltorrecillajimenez/Documents/rafiqui-operators-mobile/rafiqui_operators_mobile && flutter run
```

2. Revisar que:
   - Los botones tienen gradiente rosa
   - Las tarjetas tienen sombras sutiles
   - La navegación inferior tiene el efecto de gradiente al seleccionar
   - Los colores coinciden con la paleta de la web
   - El espaciado es consistente en todas las pantallas
