#!/bin/bash

# SocorroApp Build & Verification Script
# This script checks for required tools and attempts to build the project using Gradle.

echo "------------------------------------------"
echo "SocorroApp: Environment Verification"
echo "------------------------------------------"

# 1. Check for Java (Required for Gradle/Android)
if type -p java > /dev/null; then
    echo "[OK] Java found:"
    java -version 2>&1 | head -n 1
else
    echo "[ERROR] Java is not installed. Please install JDK 17 or later."
    exit 1
fi

# 2. Check for Android SDK (Required for Android builds)
if [ -z "$ANDROID_HOME" ]; then
    echo "[WARNING] ANDROID_HOME environment variable is not set."
    echo "          Building might fail if the SDK is not in a standard location."
else
    echo "[OK] ANDROID_HOME is set to: $ANDROID_HOME"
fi

# 3. Check for Gradle
# We will check for local 'gradle' command. 
# Usually, Android projects use a wrapper (./gradlew), but we'll check the system first.
if type -p gradle > /dev/null; then
    echo "[OK] Gradle found:"
    gradle -v | grep "Gradle"
else
    echo "[INFO] System Gradle not found. I will try to generate/use the Gradle Wrapper if possible."
fi

echo ""
echo "------------------------------------------"
echo "SocorroApp: Project Integrity Check"
echo "------------------------------------------"

# 4. Check critical files
FILES=("build.gradle" "settings.gradle" "app/build.gradle" "app/src/main/AndroidManifest.xml")
MISSING=0

for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "[OK] Found $file"
    else
        echo "[MISSING] $file"
        MISSING=1
    fi
done

if [ $MISSING -eq 1 ]; then
    echo "[ERROR] Project structure is incomplete. Please check missing files."
    exit 1
fi

echo ""
echo "------------------------------------------"
echo "SocorroApp: Attempting Build"
echo "------------------------------------------"

# Note: Since I don't have the Android SDK installed in this CLI environment, 
# a full build will likely fail. However, we can run 'gradle help' or 'gradle tasks'
# to verify that the build scripts are syntactically correct.

if type -p gradle > /dev/null; then
    echo "Running 'gradle tasks' to verify build scripts..."
    gradle tasks --quiet
    if [ $? -eq 0 ]; then
        echo "[SUCCESS] Build scripts are valid."
    else
        echo "[FAILED] Build scripts have errors or Android SDK is missing."
    fi
else
    echo "[SKIP] Gradle build skipped because 'gradle' command is not available."
    echo "       To build the app, open this folder in Android Studio or install Gradle."
fi

echo ""
echo "Verification complete."
