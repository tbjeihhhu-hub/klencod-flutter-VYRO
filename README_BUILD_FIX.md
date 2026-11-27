# Android build configuration notes

This project uses Flutter Android embedding V2:
- `MainActivity.kt` extends `io.flutter.embedding.android.FlutterActivity`.
- The manifest declares `flutterEmbedding` as `2`.
- The app uses the Flutter Gradle plugin DSL in `android/app/build.gradle`.
- Java and Kotlin compile targets are set to 17.

## Clean build

Run from the project root:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

If building in GitHub Actions, use the workflow in `.github/workflows/main.yml`. It sets up Java 17 and Flutter stable before building.

Do not add the legacy Flutter Gradle script (`flutter.gradle`) or Android v1 embedding (`io.flutter.app.*`). Keep `android/local.properties` local to your machine; it is intentionally excluded from the ZIP and Git.


## Flutter 3.47.2 compatibility
The Android Gradle Plugin is pinned to `8.11.1` in `android/settings.gradle`. This meets Flutter 3.47.2 minimum AGP requirement. Gradle wrapper remains `8.14` and Java 17. Do not set AGP to 9.x for this project.
