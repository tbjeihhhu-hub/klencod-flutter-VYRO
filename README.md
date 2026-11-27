# VYRO — Flutter short-video social app

A Flutter Android UI prototype for VYRO, a short-video social platform.

## Project details
- Flutter app / Dart
- Android application ID: `com.vyro.social`
- Version: `1.0.0+1`
- Android minimum SDK: 24
- Java / Kotlin target: 17
- Android target SDK: 35

## Included
- Dark neon UI with purple/cyan accents
- Vertical demo video feed and story row
- Like interaction and comments sheet
- Discover screen with trending tags and creator cards
- Inbox and profile mock screens
- Create/upload bottom sheet
- App icon and Android launcher resources

## Open and build
Open this project root (the folder containing `pubspec.yaml`) in Flutter or Klencod IDE.

```bash
flutter clean
flutter pub get
flutter analyze
flutter build apk --release
```

The release APK is generated at:

`build/app/outputs/flutter-apk/app-release.apk`

## Android build versions
- Android Gradle Plugin: 8.11.1 (required by Flutter 3.47.2)
- Gradle wrapper: 8.14
- Java: 17

## GitHub Actions
The workflow at `.github/workflows/main.yml` runs on pushes to `main`/`master` and can also be started manually from the Actions tab. It installs Java 17 and Flutter stable, analyzes the project, builds the release APK, and uploads it as an artifact.

## Prototype limitations
This is a front-end demo. Login, real video playback/upload, camera/gallery integration, persistent profiles, real chat, backend storage, moderation, notifications, and a recommendation service are not connected yet. Demo interactions display local feedback only.
