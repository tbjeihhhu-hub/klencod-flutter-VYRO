# Android build compatibility fix

This project uses Flutter Android embedding V2:
- `MainActivity` extends `io.flutter.embedding.android.FlutterActivity`.
- `AndroidManifest.xml` declares `flutterEmbedding` value `2`.
- The app icon points to a bundled drawable resource.

If a GitHub Actions build still reports `Build failed due to use of deleted Android v1 embedding`, ensure the workflow checks out this project revision and that no old `android/app/src/main/java/.../MainActivity.java` or Kotlin activity extends `io.flutter.app.FlutterActivity` / `io.flutter.app.FlutterActivity` remains. Remove any legacy `apply from: "$flutterRoot/packages/flutter_tools/gradle/flutter.gradle"` and use the Flutter Gradle plugin in `android/app/build.gradle`.

Build commands:
```
flutter clean
flutter pub get
flutter build apk --release
```
