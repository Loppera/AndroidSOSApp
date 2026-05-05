# SocorroApp Design Document

**Date:** 2026-05-05
**Topic:** Simple SOS Android Application
**Author:** Gemini CLI

## 1. Overview
SocorroApp is a minimalist Android application designed for emergency situations. Its primary goal is to allow a user to send a distress message with their current location to multiple pre-configured contacts with a single tap.

## 2. Core Requirements
- **One-Tap SOS:** Pressing the main SOS icon sends the message immediately without further confirmation.
- **Hidden Configuration:** Configuration (adding numbers, editing message) is hidden behind a swipe-up gesture to keep the main interface simple for the end-user.
- **SMS Automation:** Uses standard SMS to ensure 100% automated delivery (no manual "Send" tap required).
- **Hybrid Location:** Fetches coordinates using both GPS (precise) and Network/Wi-Fi (approximate fallback) to ensure a location is sent even if GPS is disabled.
- **Customization:** User can set multiple phone numbers and a custom text message.

## 3. Architecture & Components

### 3.1 User Interface
- **Main Activity:**
    - Displays a large SOS button in the center.
    - Listens for a `Swipe Up` gesture to navigate to the Configuration Screen.
- **Configuration Screen:**
    - Simple list to add/delete phone numbers.
    - Text field to edit the custom SOS message.
    - Save button to persist changes.

### 3.2 Logic Layers
- **Location Engine:** Uses `FusedLocationProviderClient` to request the most accurate location available (PRIORITY_HIGH_ACCURACY with fallback to PRIORITY_BALANCED_POWER_ACCURACY).
- **Messaging Engine:** Loops through the saved contact list and uses `SmsManager` to send the payload.
- **Storage:** Uses `SharedPreferences` to store:
    - `List<String>` of phone numbers.
    - `String` for the custom message template.

## 4. Data Flow
1. **Trigger:** User taps the SOS button.
2. **Location Fetch:**
    - App requests current location.
    - If GPS is off, it uses Network location.
    - Result: `latitude`, `longitude`.
3. **Message Assembly:**
    - Template: `[Custom Message] My location: https://www.google.com/maps?q=[lat],[lng]`
4. **Distribution:**
    - App retrieves contacts from `SharedPreferences`.
    - App sends one SMS per contact in a background thread.
5. **Feedback:**
    - Short toast or visual change on the SOS button confirms "SOS Sent".

## 5. Permissions
The app requires the following permissions to be granted at first launch:
- `android.permission.SEND_SMS`: Required to automate the message sending.
- `android.permission.ACCESS_FINE_LOCATION`: Required for GPS-level accuracy.
- `android.permission.ACCESS_COARSE_LOCATION`: Required for Network-level fallback accuracy.

## 6. Error Handling
- **No Contacts:** If no numbers are configured, clicking SOS will show an alert directing the user to the configuration screen.
- **Location Unavailable:** If no location can be determined at all, the app will send the message with a "Location unavailable" note instead of the link.
- **Permission Denied:** If permissions are missing, the app will re-prompt the user upon clicking the SOS button.

## 7. Future Considerations (Out of Scope)
- Voice activation (e.g., "Help! Help!").
- Automatic audio recording.
- Sending to a central emergency server.
