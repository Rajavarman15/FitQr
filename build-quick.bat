@echo off
REM FitQR Quick Build
REM One-command build script

cd /d "c:\Users\varma\AndroidStudioProjects\FitQR"
set JAVA_HOME=C:\Program Files\Java\jdk-17
echo Building FitQR...
echo.
call .\gradlew.bat clean build
echo.
if errorlevel 1 (
    echo Build failed. Check the errors above.
    echo Common fixes:
    echo - Delete .gradle folder: rmdir /s /q .gradle
    echo - Verify Java: java -version
    echo - Check SDK path in local.properties
    pause
) else (
    echo.
    echo ===================================
    echo  Build Successful!
    echo ===================================
    echo APK: app\build\outputs\apk\debug\app-debug.apk
    echo.
    echo To install:
    echo   adb install app\build\outputs\apk\debug\app-debug.apk
    echo.
    pause
)
