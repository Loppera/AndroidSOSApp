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
