package com.example.minder

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import io.flutter.Log

/**
 * Accessibility Service for detecting when monitored apps are opened
 * This provides more reliable detection than UsageStatsManager alone
 */
class AccessibilityService : AccessibilityService() {
    companion object {
        private const val TAG = "AccessibilityService"
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        when (event.eventType) {
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> {
                val packageName = event.packageName?.toString()
                if (!packageName.isNullOrEmpty()) {
                    Log.d(TAG, "App opened: $packageName")
                    // Send to Flutter via MethodChannel
                    MainActivity.platformChannel?.invokeMethod(
                        "onAppOpened",
                        mapOf("packageName" to packageName)
                    )
                }
            }
        }
    }

    override fun onInterrupt() {
        Log.d(TAG, "AccessibilityService interrupted")
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.d(TAG, "AccessibilityService connected")

        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags = AccessibilityServiceInfo.FLAG_INCLUDE_NOT_IMPORTANT_VIEWS
        }
        serviceInfo = info
    }
}
