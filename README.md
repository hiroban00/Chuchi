# Chuchi

Mascota virtual 2D multiplataforma (iOS y Android) construida en Flutter.

## Compilar `.apk` (Android) y `.ipa` (iOS) gratis en la nube con GitHub Actions

Este proyecto incluye el flujo automático [`.github/workflows/build.yml`](.github/workflows/build.yml) que ejecuta las pruebas y genera ambos instaladores sin instalar nada pesado en Windows.

### 1. Subir el proyecto a GitHub
1. Crea un repositorio nuevo en [GitHub](https://github.com/new) (por ejemplo `chuchi`).
2. Sube todo el contenido de esta carpeta (incluyendo la carpeta `.github/`).
   - Si usas la web de GitHub, asegúrate de arrastrar también la carpeta oculta `.github`, o sube desde GitHub Desktop / Git.

### 2. Descargar el `.apk` y el `.ipa`
1. En tu repositorio de GitHub abre la pestaña **Actions**.
2. Entra en la ejecución **Build Chuchi (Android APK + iOS IPA)** (si no inició sola, haz clic en **Run workflow**).
3. Al finalizar, baja hasta la sección **Artifacts**:
   - **`chuchi-android-apk`**: contiene `app-release.apk` listo para instalar en Android.
   - **`chuchi-ios-unsigned-ipa`**: contiene `chuchi-ios-unsigned.ipa` listo para instalar en iPhone con **Sideloadly** o **AltStore**.

### 3. Instalar en tu celular
- **Android:** descomprime `chuchi-android-apk.zip`, pasa `app-release.apk` a tu celular y ábrelo para instalar (activa *"Instalar apps desconocidas"* si lo solicita).
- **iOS (iPhone/iPad):** descomprime `chuchi-ios-unsigned-ipa.zip`, abre **Sideloadly** o **AltStore** en Windows, conecta tu iPhone por USB e instala `chuchi-ios-unsigned.ipa` con tu Apple ID (en cuentas gratuitas se renueva cada 7 días; para TestFlight/App Store se requiere cuenta Apple Developer de pago).

---

## Compilación local (opcional, si tienes Flutter instalado)

```bash
flutter create --platforms=android,ios --org com.chuchi.app --project-name chuchi .
flutter pub get
flutter test
flutter build apk --release
```
