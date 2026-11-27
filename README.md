# VYRO — Flutter social video app starter

**App name:** VYRO  
**Android application ID:** `com.vyro.social`  
**Version:** `1.0.0+1`  
**Target:** Android API 35 (Android 15)

## Included in this starter
- Dark neon theme: charcoal, electric purple and cyan
- Glassmorphism buttons and bottom navigation
- Vertical swipe video-feed prototype with sample content
- Stories row, likes, comments sheet, share action
- Discover/search screen, inbox mock screen, profile screen
- Create/upload action sheet (camera/gallery integration marked as next step)
- App icon artwork in `assets/vyro_icon.png`

## Import in Klencod IDE
1. Download and extract this ZIP if Klencod asks for a ZIP archive, or choose **Import Project → ZIP** in Klencod IDE 1.3.
2. Open the project folder named `vyro_project`.
3. Run Flutter Pub Get / Get Dependencies.
4. Build APK.

If the IDE requires a generated Android platform folder, create a new Flutter project in Klencod with the same package ID and copy `lib/`, `assets/`, and `pubspec.yaml` from this project into it.

## Important
This is a functional UI prototype with local demo interactions. A production social network still needs backend authentication, video storage/transcoding/CDN, real camera and gallery upload, moderation/reporting, notifications, chat service, recommendation system, privacy policy, and monetization integration. No user data is sent anywhere by this starter.
