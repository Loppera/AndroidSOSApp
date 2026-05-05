# AndroidSOSApp

A minimalist, one-tap SOS application for Android that sends automated SMS messages with your current location to a list of emergency contacts.

## 🚀 Features

*   **One-Tap SOS:** Press the giant SOS button to trigger an immediate emergency alert.
*   **Automated SMS:** Sends a distress message via standard SMS to ensure delivery even without a data connection.
*   **Hidden Configuration:** A swipe-up gesture from the bottom of the main screen reveals settings to prevent accidental changes by the end-user.
*   **Hybrid Location Retrieval:** Automatically fetches the most accurate location available using GPS and Network/Wi-Fi fallback.
*   **Google Maps Integration:** Includes a direct Google Maps link in the message so rescuers can navigate to your location instantly.
*   **Privacy-First:** All data (contacts and messages) is stored locally on the device.

## 📱 How to Use

1.  **Grant Permissions:** On first launch, the app will request SMS and Location permissions. These are required for the app to function.
2.  **Configuration:** 
    *   **Swipe UP** from the bottom of the main screen.
    *   Enter your emergency contacts (comma-separated phone numbers).
    *   Customize your SOS message if desired.
    *   Tap **Save Configuration**.
3.  **Emergency:** In a distress situation, simply tap the large **SOS** button once. The app will fetch your location and send the message to all saved contacts.

## 🛠️ Technical Details

*   **Language:** Kotlin
*   **Build System:** Gradle
*   **Min SDK:** 24 (Android 7.0)
*   **Target SDK:** 34 (Android 14)
*   **Key Libraries:** Google Play Services Location (FusedLocationProviderClient), AndroidView System.

## 🏗️ Building from Source

To build this project locally:

1.  Clone the repository:
    ```bash
    git clone https://github.com/YOUR_USERNAME/AndroidSOSApp.git
    ```
2.  Open the project in **Android Studio**.
3.  Ensure you have the **Android SDK** installed.
4.  If building from the command line, create a `local.properties` file with your SDK path:
    ```properties
    sdk.dir=/path/to/your/android/sdk
    ```
5.  Run `./gradlew assembleDebug` to build the APK.

## ⚠️ Disclaimer

This application is provided "as is" and is intended for educational purposes and personal safety. The effectiveness of the SOS message depends on mobile network availability, GPS signal, and correct configuration. The authors are not responsible for any failure in communication during an actual emergency.

---
Created by loppera
