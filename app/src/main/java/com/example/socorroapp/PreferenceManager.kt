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
