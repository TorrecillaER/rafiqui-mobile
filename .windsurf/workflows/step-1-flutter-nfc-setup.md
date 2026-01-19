---
description: Configurar Flutter con permisos NFC para Android e iOS
---

# Configuración de Flutter con Permisos NFC

Este workflow configura el proyecto Flutter para habilitar la lectura de tags NFC en dispositivos Android e iOS.

## Contexto del Proyecto

**Rafiqui Operators Mobile** es la app para operarios que:
- Escanean tags NFC pegados en paneles solares
- Vinculan paneles a solicitudes de recolección
- Registran datos de inspección (voltaje, fotos)
- Marcan paneles como candidatos a Arte/Reuso/Reciclaje

## Requisitos Previos

1. Flutter SDK instalado (versión 3.x+)
2. Android Studio con SDK configurado
3. Xcode instalado (para iOS)
4. Dispositivo físico con NFC (el emulador NO soporta NFC)

## Pasos

### 1. Verificar instalación de Flutter

```bash
flutter doctor
```

Asegúrate de que no haya errores críticos.

### 2. Agregar dependencia NFC

Editar `pubspec.yaml` y agregar:

```yaml
dependencies:
  flutter:
    sdk: flutter
  nfc_manager: ^3.3.0
```

// turbo
### 3. Instalar dependencias

```bash
flutter pub get
```

### 4. Configurar permisos Android

Editar `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    
    <!-- Permisos NFC -->
    <uses-permission android:name="android.permission.NFC" />
    <uses-feature android:name="android.hardware.nfc" android:required="true" />
    
    <application
        android:label="rafiqui_operators_mobile"
        ...>
        
        <activity
            android:name=".MainActivity"
            ...>
            
            <!-- Intent filter para detectar tags NFC -->
            <intent-filter>
                <action android:name="android.nfc.action.NDEF_DISCOVERED"/>
                <category android:name="android.intent.category.DEFAULT"/>
            </intent-filter>
            
            <intent-filter>
                <action android:name="android.nfc.action.TAG_DISCOVERED"/>
                <category android:name="android.intent.category.DEFAULT"/>
            </intent-filter>
            
        </activity>
    </application>
</manifest>
```

### 5. Configurar permisos iOS

Editar `ios/Runner/Info.plist` y agregar dentro de `<dict>`:

```xml
<key>NFCReaderUsageDescription</key>
<string>Esta app necesita acceso a NFC para escanear tags de paneles solares</string>
<key>com.apple.developer.nfc.readersession.iso7816.select-identifiers</key>
<array>
    <string>D2760000850101</string>
</array>
```

### 6. Configurar entitlements iOS

Crear/editar `ios/Runner/Runner.entitlements`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.nfc.readersession.formats</key>
    <array>
        <string>NDEF</string>
        <string>TAG</string>
    </array>
</dict>
</plist>
```

### 7. Verificar configuración

// turbo
```bash
flutter analyze
```

## Verificación Final

- [ ] `flutter pub get` ejecutado sin errores
- [ ] `AndroidManifest.xml` tiene permisos NFC
- [ ] `Info.plist` tiene descripción de uso NFC
- [ ] `Runner.entitlements` configurado para iOS
- [ ] `flutter analyze` sin errores críticos


