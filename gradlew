#!/bin/sh
set -e

APP_HOME=$(cd "$(dirname "$0")" && pwd)
WRAPPER_JAR="$APP_HOME/gradle/wrapper/gradle-wrapper.jar"

if [ -f "$WRAPPER_JAR" ]; then
    JAVA_CMD="${JAVA_HOME:+$JAVA_HOME/bin/}java"
    exec "$JAVA_CMD" -Xmx64m -Xms64m -jar "$WRAPPER_JAR" "$@"
elif command -v gradle >/dev/null 2>&1; then
    echo "ملاحظة: ملف gradle-wrapper.jar غير موجود بعد؛ جاري استخدام Gradle المثبّت على النظام." >&2
    exec gradle "$@"
else
    echo "خطأ: افتح المشروع في Android Studio لتوليد gradle-wrapper.jar أو ثبّت Gradle 8.10.2." >&2
    exit 1
fi
