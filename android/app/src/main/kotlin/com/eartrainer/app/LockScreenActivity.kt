package com.eartrainer.app

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager

/**
 * LockScreenActivity
 * Shows the Flutter challenge UI above the Android lock screen.
 */
class LockScreenActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Show above lock screen
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
            )
        }

        // Launch Flutter MainActivity with lock screen mode
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("mode", "lock_screen_challenge")
        }
        startActivity(intent)
        finish()
    }
}

/**
 * LockScreenManager
 * Manages enabling/disabling the lock screen challenge feature.
 */
object LockScreenManager {

    fun enable(context: Context) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        prefs.edit().putBoolean("flutter.lock_screen_enabled", true).apply()
    }

    fun disable(context: Context) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        prefs.edit().putBoolean("flutter.lock_screen_enabled", false).apply()
    }

    fun grantUnlock(context: Context) {
        // Nothing to do - Flutter UI dismisses itself, system unlock proceeds normally
    }

    fun isEnabled(context: Context): Boolean {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        return prefs.getBoolean("flutter.lock_screen_enabled", false)
    }
}

/**
 * ScreenReceiver
 * Listens for screen on events and triggers challenge when appropriate.
 */
class ScreenReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_SCREEN_ON,
            Intent.ACTION_USER_PRESENT -> {
                if (LockScreenManager.isEnabled(context) &&
                    EarTrainerAccessibilityService.isEnabled(context)) {
                    EarTrainerAccessibilityService.triggerChallenge(context)
                }
            }
        }
    }
}

/**
 * BootReceiver
 * Re-registers receivers after device reboot.
 */
class BootReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            // Service auto-starts via Accessibility Service framework
        }
    }
}
