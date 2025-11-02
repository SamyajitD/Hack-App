\
    @echo off
    setlocal
    cd /d "%~dp0"
    flutter pub get || goto :error
    flutter create . --platforms=android || goto :error
    flutter doctor --android-licenses
    flutter build apk --debug || goto :error
    echo APK: build\app\outputs\flutter-apk\app-debug.apk
    exit /b 0
    :error
    echo Build failed. See log above.
    exit /b 1
