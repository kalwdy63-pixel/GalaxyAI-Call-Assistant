@echo off
setlocal
set APP_HOME=%~dp0
set WRAPPER_JAR=%APP_HOME%gradle\wrapper\gradle-wrapper.jar

if exist "%WRAPPER_JAR%" (
    if defined JAVA_HOME (
        "%JAVA_HOME%\bin\java.exe" -Xmx64m -Xms64m -jar "%WRAPPER_JAR%" %*
    ) else (
        java -Xmx64m -Xms64m -jar "%WRAPPER_JAR%" %*
    )
    exit /b %ERRORLEVEL%
)

where gradle >nul 2>nul
if %ERRORLEVEL%==0 (
    echo Note: gradle-wrapper.jar not found yet; using system Gradle.
    gradle %*
    exit /b %ERRORLEVEL%
)

echo Error: Open this project in Android Studio to generate gradle-wrapper.jar or install Gradle 8.10.2.
exit /b 1
