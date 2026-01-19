---
description: Crear proyecto Flutter para Rafiqui Operators Mobile
---

# Inicializar Proyecto Flutter

Este workflow crea el proyecto Flutter base para la aplicación móvil de operarios de Rafiqui.

## Contexto del Proyecto

**Rafiqui Operators Mobile** es la app para operarios que:
- Escanean tags NFC pegados en paneles solares
- Vinculan paneles a solicitudes de recolección
- Registran datos de inspección (voltaje, fotos)
- Marcan paneles como candidatos a Arte/Reuso/Reciclaje

## Requisitos Previos

1. Flutter SDK instalado (versión 3.x+)
2. Android Studio con SDK configurado
3. Xcode instalado (para iOS, solo en macOS)

### Verificar instalación de Flutter

// turbo
```bash
flutter --version
```

Si no está instalado, seguir: https://docs.flutter.dev/get-started/install

## Pasos

### 1. Crear proyecto Flutter

```bash
flutter create rafiqui_operators_mobile --org com.rafiqui --platforms android,ios
```

Esto crea:
- Estructura base del proyecto
- Configuración para Android e iOS
- Archivo `pubspec.yaml` con dependencias

### 2. Navegar al proyecto

```bash
cd rafiqui_operators_mobile
```

// turbo
### 3. Verificar estructura del proyecto

```bash
ls -la
```

Deberías ver:
- `android/` - Configuración Android
- `ios/` - Configuración iOS
- `lib/` - Código Dart principal
- `pubspec.yaml` - Dependencias
- `test/` - Tests

// turbo
### 4. Verificar que el proyecto compila

```bash
flutter doctor
```

### 5. Crear estructura de carpetas

Crear la estructura de carpetas para organizar el código:

```bash
mkdir -p lib/models lib/services lib/screens lib/widgets lib/utils
```

### 6. Ejecutar app en modo debug (opcional)

Si tienes un emulador o dispositivo conectado:

```bash
flutter run
```

## Estructura Final del Proyecto

```
rafiqui_operators_mobile/
├── android/                 # Configuración Android
├── ios/                     # Configuración iOS
├── lib/
│   ├── main.dart           # Punto de entrada
│   ├── models/             # Modelos de datos
│   ├── services/           # Servicios (NFC, API, etc.)
│   ├── screens/            # Pantallas de la app
│   ├── widgets/            # Widgets reutilizables
│   └── utils/              # Utilidades
├── test/                   # Tests
└── pubspec.yaml            # Dependencias
```

## Verificación Final

- [ ] Proyecto creado con `flutter create`
- [ ] `flutter doctor` sin errores críticos
- [ ] Estructura de carpetas creada en `lib/`
- [ ] App ejecuta sin errores (pantalla demo de Flutter)

## Siguiente Paso

Continuar con `/step-1-flutter-nfc-setup` para configurar los permisos NFC.
