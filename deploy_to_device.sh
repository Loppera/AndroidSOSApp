#!/bin/bash

# SocorroApp: Deploy and Test on Device Script
# This script automates the process of building and installing the app on a connected Android phone.

echo "------------------------------------------------"
echo "SocorroApp: Preparing for Device Deployment"
echo "------------------------------------------------"

# 1. Check for ADB (Android Debug Bridge)
if ! type -p adb > /dev/null; then
    echo "[ERROR] 'adb' command not found. Please install Android Platform Tools."
    echo "        Link: https://developer.android.com/studio/releases/platform-tools"
    exit 1
fi

# 2. Check if a device is connected
DEVICE_COUNT=$(adb devices | grep -v "List of devices" | grep "device" | wc -l)
if [ "$DEVICE_COUNT" -eq 0 ]; then
    echo "[ERROR] No Android device detected via ADB."
    echo "        Ensure: 1. Your phone is connected via USB."
    echo "                2. USB Debugging is enabled in Developer Options."
    echo "                3. You have 'trusted' this computer on the phone screen."
    exit 1
else
    echo "[OK] Found $DEVICE_COUNT device(s) connected."
    adb devices | grep -v "List of devices" | grep "device"
fi

# 3. Check for Android SDK (Required for local build)
if [ -z "$ANDROID_HOME" ] && [ ! -d "$HOME/Android/Sdk" ]; then
    echo "[WARNING] ANDROID_HOME is not set and Sdk not found in default location."
    echo "          The build might fail if Gradle cannot find the Android SDK."
fi

# 4. Attempt to Build and Install
echo ""
echo "------------------------------------------------"
echo "Building and Installing SOS Application..."
echo "------------------------------------------------"

# We use the Gradle Wrapper (gradlew) if it exists, otherwise the system 'gradle'
if [ -f "./gradlew" ]; then
    GRADLE_CMD="./gradlew"
else
    GRADLE_CMD="gradle"
fi

# Execute build and install
# 'installDebug' builds the debug APK and installs it on the connected device.
$GRADLE_CMD installDebug

if [ $? -eq 0 ]; then
    echo ""
    echo "[SUCCESS] SocorroApp has been installed on your device!"
    echo "------------------------------------------------"
    echo "NEXT STEPS:"
    echo "1. Look for 'SocorroApp' in your app drawer."
    echo "2. Open it and GRANT Permissions (SMS & Location)."
    echo "3. SWIPE UP from the bottom to enter your phone numbers."
    echo "4. Push the SOS button to test (Alert: This will send real SMS!)."
    echo "------------------------------------------------"
    
    # Optional: Automatically start the app
    echo "Starting SocorroApp on device..."
    adb shell am start -n com.example.socorroapp/.MainActivity
else
    echo ""
    echo "[FAILED] Build or Installation failed."
    echo "Common fixes:"
    echo "- Ensure you have the Android SDK installed."
    echo "- Check if your phone screen is unlocked."
    echo "- Run 'gradle clean' if you see build conflicts."
fi
