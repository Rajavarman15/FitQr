@echo off
REM FitQR Build Script
REM This script sets up the environment and builds the FitQR Android application

echo.
echo ========================================
echo   FitQR Android Build Script
echo ========================================
echo.

REM Set Java Home
echo [1/4] Setting JAVA_HOME to JDK-17...
set "JAVA_HOME=C:\Program Files\Java\jdk-17"
if not exist "%JAVA_HOME%" (
    echo ERROR: Java 17 not found at %JAVA_HOME%
    echo Please install Java 17 or update the path
    exit /b 1
)
echo ✓ JAVA_HOME set to: %JAVA_HOME%

REM Verify Gradle
echo.
echo [2/4] Verifying Gradle installation...
call gradlew.bat --version > nul 2>&1
if errorlevel 1 (
    echo ERROR: Gradle wrapper not found
    exit /b 1
)
echo ✓ Gradle verified

REM Clean
echo.
echo [3/4] Cleaning previous builds...
call gradlew.bat clean > nul 2>&1
if errorlevel 1 (
    echo WARNING: Clean failed, continuing anyway
)
echo ✓ Clean complete

REM Build
echo.
echo [4/4] Building FitQR application...
call gradlew.bat build
if errorlevel 1 (
    echo.
    echo ❌ BUILD FAILED
    echo.
    echo Troubleshooting steps:
    echo 1. Delete .gradle folder: rmdir /s /q .gradle
    echo 2. Check Java: java -version
    echo 3. Run with debug: gradlew.bat build --stacktrace
    exit /b 1
)

echo.
echo ========================================
echo   ✅ BUILD SUCCESSFUL
echo ========================================
echo.
echo APK Location: app\build\outputs\apk\debug\app-debug.apk
echo.
echo Next steps:
echo 1. Install APK: adb install app\build\outputs\apk\debug\app-debug.apk
echo 2. Run on device: adb shell am start -n com.example.fitqr/.MainActivity
echo.
pause
