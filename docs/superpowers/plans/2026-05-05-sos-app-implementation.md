# SocorroApp Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a minimalist Android SOS application that sends an automated SMS with location data when a button is pressed.

**Architecture:** A single-screen app with a large SOS button. A hidden Settings screen is accessed via a swipe-up gesture. Data is persisted via SharedPreferences. Location is fetched using FusedLocationProviderClient.

**Tech Stack:** Kotlin, Android View System (XML), Gradle, Google Play Services Location API.

---

### Task 1: Project Scaffolding & Dependencies

**Files:**
- Create: `build.gradle` (Project)
- Create: `app/build.gradle`
- Create: `settings.gradle`
- Create: `app/src/main/AndroidManifest.xml`

- [ ] **Step 1: Create project-level build.gradle**
```gradle
buildscript {
    ext.kotlin_version = '1.9.0'
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath 'com.android.tools.build:gradle:8.1.0'
        classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version"
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
```

- [ ] **Step 2: Create settings.gradle**
```gradle
rootProject.name = "SocorroApp"
include ':app'
```

- [ ] **Step 3: Create app-level build.gradle**
```gradle
plugins {
    id 'com.android.application'
    id 'kotlin-android'
}

android {
    namespace 'com.example.socorroapp'
    compileSdk 34

    defaultConfig {
        applicationId "com.example.socorroapp"
        minSdk 24
        targetSdk 34
        versionCode 1
        versionName "1.0"
    }

    buildTypes {
        release {
            minifyEnabled false
        }
    }
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
    kotlinOptions {
        jvmTarget = '1.8'
    }
}

dependencies {
    implementation 'androidx.core:core-ktx:1.12.0'
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'com.google.android.material:material:1.10.0'
    implementation 'androidx.constraintlayout:constraintlayout:2.1.4'
    implementation 'com.google.android.gms:play-services-location:21.0.1'
}
```

- [ ] **Step 4: Create AndroidManifest.xml with permissions**
```xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.SEND_SMS" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

    <application
        android:allowBackup="true"
        android:icon="@mipmap/ic_launcher"
        android:label="SocorroApp"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:supportsRtl="true"
        android:theme="@style/Theme.AppCompat.Light.NoActionBar">
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <activity android:name=".SettingsActivity" />
    </application>
</manifest>
```

- [ ] **Step 5: Commit**
```bash
git add .
git commit -m "chore: initial project scaffolding and dependencies"
```

---

### Task 2: Data Persistence (PreferenceManager)

**Files:**
- Create: `app/src/main/java/com/example/socorroapp/PreferenceManager.kt`

- [ ] **Step 1: Implement PreferenceManager to store contacts and message**
```kotlin
package com.example.socorroapp

import android.content.Context
import android.content.SharedPreferences

class PreferenceManager(context: Context) {
    private val prefs: SharedPreferences = context.getSharedPreferences("sos_prefs", Context.MODE_PRIVATE)

    companion object {
        private const val KEY_CONTACTS = "contacts"
        private const val KEY_MESSAGE = "sos_message"
        private const val DEFAULT_MESSAGE = "I need help!"
    }

    fun saveContacts(contacts: List<String>) {
        prefs.edit().putStringSet(KEY_CONTACTS, contacts.toSet()).apply()
    }

    fun getContacts(): List<String> {
        return prefs.getStringSet(KEY_CONTACTS, emptySet())?.toList() ?: emptyList()
    }

    fun saveMessage(message: String) {
        prefs.edit().putString(KEY_MESSAGE, message).apply()
    }

    fun getMessage(): String {
        return prefs.getString(KEY_MESSAGE, DEFAULT_MESSAGE) ?: DEFAULT_MESSAGE
    }
}
```

- [ ] **Step 2: Commit**
```bash
git add app/src/main/java/com/example/socorroapp/PreferenceManager.kt
git commit -m "feat: add PreferenceManager for data persistence"
```

---

### Task 3: Location and SMS Helpers

**Files:**
- Create: `app/src/main/java/com/example/socorroapp/LocationHelper.kt`
- Create: `app/src/main/java/com/example/socorroapp/SmsHelper.kt`

- [ ] **Step 1: Implement LocationHelper**
```kotlin
package com.example.socorroapp

import android.annotation.SuppressLint
import android.content.Context
import android.location.Location
import com.google.android.gms.location.FusedLocationProviderClient
import com.google.android.gms.location.LocationServices
import com.google.android.gms.location.Priority
import com.google.android.gms.tasks.Task

class LocationHelper(context: Context) {
    private val fusedLocationClient: FusedLocationProviderClient =
        LocationServices.getFusedLocationProviderClient(context)

    @SuppressLint("MissingPermission")
    fun getLastLocation(callback: (Location?) -> Unit) {
        fusedLocationClient.lastLocation.addOnCompleteListener { task ->
            if (task.isSuccessful && task.result != null) {
                callback(task.result)
            } else {
                // Fallback to fresh location request if last location is null
                fusedLocationClient.getCurrentLocation(Priority.PRIORITY_BALANCED_POWER_ACCURACY, null)
                    .addOnCompleteListener { freshTask ->
                        callback(freshTask.result)
                    }
            }
        }
    }
}
```

- [ ] **Step 2: Implement SmsHelper**
```kotlin
package com.example.socorroapp

import android.telephony.SmsManager

class SmsHelper {
    fun sendSms(phoneNumber: String, message: String) {
        try {
            val smsManager: SmsManager = SmsManager.getDefault()
            smsManager.sendTextMessage(phoneNumber, null, message, null, null)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
```

- [ ] **Step 3: Commit**
```bash
git add app/src/main/java/com/example/socorroapp/LocationHelper.kt app/src/main/java/com/example/socorroapp/SmsHelper.kt
git commit -m "feat: add location and sms helpers"
```

---

### Task 4: Main Activity & SOS Logic

**Files:**
- Create: `app/src/main/res/layout/activity_main.xml`
- Create: `app/src/main/java/com/example/socorroapp/MainActivity.kt`

- [ ] **Step 1: Create activity_main.xml with a large SOS button**
```xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.constraintlayout.widget.ConstraintLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/mainLayout"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#FFFFFF">

    <Button
        android:id="@+id/btnSos"
        android:layout_width="250dp"
        android:layout_height="250dp"
        android:background="@android:color/holo_red_dark"
        android:text="SOS"
        android:textColor="#FFFFFF"
        android:textSize="48sp"
        android:textStyle="bold"
        app:layout_constraintBottom_toBottomOf="parent"
        app:layout_constraintEnd_toEndOf="parent"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintTop_toTopOf="parent" />

</androidx.constraintlayout.widget.ConstraintLayout>
```

- [ ] **Step 2: Implement MainActivity with gesture detection and SOS logic**
```kotlin
package com.example.socorroapp

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.view.GestureDetector
import android.view.MotionEvent
import android.widget.Button
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat

class MainActivity : AppCompatActivity() {
    private lateinit var prefManager: PreferenceManager
    private lateinit var locationHelper: LocationHelper
    private lateinit var smsHelper: SmsHelper
    private lateinit var gestureDetector: GestureDetector

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        prefManager = PreferenceManager(this)
        locationHelper = LocationHelper(this)
        smsHelper = SmsHelper()

        findViewById<Button>(R.id.btnSos).setOnClickListener {
            checkPermissionsAndSendSos()
        }

        gestureDetector = GestureDetector(this, object : GestureDetector.SimpleOnGestureListener() {
            override fun onFling(e1: MotionEvent?, e2: MotionEvent, velocityX: Float, velocityY: Float): Boolean {
                if (e1 != null && e1.y - e2.y > 100) { // Swipe up
                    startActivity(Intent(this@MainActivity, SettingsActivity::class.java))
                    return true
                }
                return false
            }
        })

        findViewById<androidx.constraintlayout.widget.ConstraintLayout>(R.id.mainLayout).setOnTouchListener { _, event ->
            gestureDetector.onTouchEvent(event)
            true
        }
    }

    private fun checkPermissionsAndSendSos() {
        val permissions = arrayOf(
            Manifest.permission.SEND_SMS,
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION
        )

        val missingPermissions = permissions.filter {
            ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }

        if (missingPermissions.isNotEmpty()) {
            ActivityCompat.requestPermissions(this, missingPermissions.toTypedArray(), 1)
        } else {
            sendSos()
        }
    }

    private fun sendSos() {
        val contacts = prefManager.getContacts()
        if (contacts.isEmpty()) {
            Toast.makeText(this, "Please add emergency contacts in settings (swipe up)", Toast.LENGTH_LONG).show()
            return
        }

        locationHelper.getLastLocation { location ->
            val baseMessage = prefManager.getMessage()
            val finalMessage = if (location != null) {
                "$baseMessage My location: https://www.google.com/maps?q=${location.latitude},${location.longitude}"
            } else {
                "$baseMessage (Location unavailable)"
            }

            contacts.forEach { number ->
                smsHelper.sendSms(number, finalMessage)
            }
            Toast.makeText(this, "SOS Sent!", Toast.LENGTH_SHORT).show()
        }
    }
}
```

- [ ] **Step 3: Commit**
```bash
git add app/src/main/res/layout/activity_main.xml app/src/main/java/com/example/socorroapp/MainActivity.kt
git commit -m "feat: implement main activity and SOS logic"
```

---

### Task 5: Settings Activity & Configuration

**Files:**
- Create: `app/src/main/res/layout/activity_settings.xml`
- Create: `app/src/main/java/com/example/socorroapp/SettingsActivity.kt`

- [ ] **Step 1: Create activity_settings.xml**
```xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:orientation="vertical"
    android:padding="16dp">

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="Emergency Contacts (comma separated)"
        android:textSize="18sp" />

    <EditText
        android:id="@+id/etContacts"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:hint="e.g. 123456789,987654321" />

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_marginTop="16dp"
        android:text="SOS Message"
        android:textSize="18sp" />

    <EditText
        android:id="@+id/etMessage"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:hint="I need help!" />

    <Button
        android:id="@+id/btnSave"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_marginTop="32dp"
        android:text="Save Configuration" />

</LinearLayout>
```

- [ ] **Step 2: Implement SettingsActivity**
```kotlin
package com.example.socorroapp

import android.os.Bundle
import android.widget.Button
import android.widget.EditText
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity

class SettingsActivity : AppCompatActivity() {
    private lateinit var prefManager: PreferenceManager

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_settings)

        prefManager = PreferenceManager(this)

        val etContacts = findViewById<EditText>(R.id.etContacts)
        val etMessage = findViewById<EditText>(R.id.etMessage)
        val btnSave = findViewById<Button>(R.id.btnSave)

        etContacts.setText(prefManager.getContacts().joinToString(","))
        etMessage.setText(prefManager.getMessage())

        btnSave.setOnClickListener {
            val contacts = etContacts.text.toString().split(",").map { it.trim() }.filter { it.isNotEmpty() }
            val message = etMessage.text.toString()

            prefManager.saveContacts(contacts)
            prefManager.saveMessage(message)

            Toast.makeText(this, "Configuration Saved", Toast.LENGTH_SHORT).show()
            finish()
        }
    }
}
```

- [ ] **Step 3: Commit**
```bash
git add app/src/main/res/layout/activity_settings.xml app/src/main/java/com/example/socorroapp/SettingsActivity.kt
git commit -m "feat: implement settings activity"
```
