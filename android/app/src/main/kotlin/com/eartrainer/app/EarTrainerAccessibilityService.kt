package com.eartrainer.app

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.text.TextUtils
import android.view.accessibility.AccessibilityEvent

/**
 * EarTrainerAccessibilityService
 *
 * Monitors screen unlock events and triggers the ear training challenge
 * overlay before allowing the user to proceed to the home screen.
 *
 * Flow:
 *  1. Screen turns on (ACTION_SCREEN_ON broadcast → ScreenReceiver)
 *  2. ScreenReceiver notifies this service
 *  3. Service launches LockScreenActivity as overlay
 *  4. User completes challenge → LockScreenActivity finishes → phone unlocked
 */
class EarTrainerAccessibilityService : AccessibilityService() {

    companion object {
        private var instance: EarTrainerAccessibilityService? = null
        var isServiceRunning = false

        fun isEnabled(context: Context): Boolean {
            val accessibilityEnabled = try {
                Settings.Secure.getInt(
                    context.contentResolver,
                    Settings.Secure.ACCESSIBILITY_ENABLED
                )
            } catch (e: Settings.SettingNotFoundException) {
                0
            }

            if (accessibilityEnabled == 0) return false

            val service = "${context.packageName}/.EarTrainerAccessibilityService"
            val settingValue = Settings.Secure.getString(
                context.contentResolver,
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
            ) ?: return false

            val splitter = TextUtils.SimpleStringSplitter(':')
            splitter.setString(settingValue)
            while (splitter.hasNext()) {
                if (splitter.next().equals(service, ignoreCase = true)) return true
            }
            return false
        }

        fun triggerChallenge(context: Context) {
            instance?.showChallenge(context)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        isServiceRunning = true

        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or
                         AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags = AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS
            notificationTimeout = 100
        }
        serviceInfo = info
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Monitor for keyguard/unlock screen appearing
        event?.let {
            val pkg = it.packageName?.toString() ?: return
            if (pkg.contains("keyguard") || pkg.contains("lockscreen")) {
                // Keyguard appeared - note it
            }
        }
    }

    override fun onInterrupt() {
        isServiceRunning = false
    }

    override fun onDestroy() {
        super.onDestroy()
        instance = null
        isServiceRunning = false
    }

    fun showChallenge(context: Context) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val enabled = prefs.getBoolean("flutter.lock_screen_enabled", false)
        if (!enabled) return

        val intent = Intent(context, LockScreenActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
        }
        context.startActivity(intent)
    }
}
