# Build APK (Windows / Android Studio)
- Tools → SDK Manager: install Platform-Tools, Command-line Tools (latest), Android 34, Build-Tools 34.0.0
- Settings → Build → Gradle → Gradle JDK = 17
## Commands
  flutter pub get
  flutter create . --platforms=android
  flutter doctor --android-licenses
  flutter build apk --debug
APK at: build\app\outputs\flutter-apk\app-debug.apk
