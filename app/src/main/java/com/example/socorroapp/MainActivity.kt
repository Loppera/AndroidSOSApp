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
