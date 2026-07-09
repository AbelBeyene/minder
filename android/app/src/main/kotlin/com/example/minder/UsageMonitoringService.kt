package com.example.minder

import android.app.ActivityManager
import android.content.Context
import io.flutter.Log
import kotlin.concurrent.thread

/**
 * Helper class that monitors app usage
 * Tracks foreground app and usage time
 */
class UsageMonitoringService(private val context: Context) {
    companion object {
        private const val TAG = "UsageMonitoringService"
    }

    private var isMonitoring = false

    fun startMonitoring() {
        if (isMonitoring) return
        isMonitoring = true

        thread(isDaemon = true) {
            while (isMonitoring) {
                try {
                    val foregroundApp = getForegroundApp()
                    if (foregroundApp != null) {
                        val trackedApps = getTrackedApps()
                        if (trackedApps.contains(foregroundApp)) {
                            Log.d(TAG, "📱 TRACKED APP IN USE: $foregroundApp")
                        }
                    }
                    Thread.sleep(5000) // Check every 5 seconds
                } catch (e: Exception) {
                    Log.e(TAG, "Error monitoring usage", e)
                }
            }
        }
    }

    private fun getForegroundApp(): String? {
        try {
            val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val runningApps = activityManager.runningAppProcesses
            
            if (runningApps != null) {
                for (processInfo in runningApps) {
                    if (processInfo.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND) {
                        return processInfo.processName
                    }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error getting foreground app", e)
        }
        return null
    }

    private fun getTrackedApps(): List<String> {
        // Get tracked apps from MainActivity
        return MainActivity.getTrackedPackages()
    }

    fun stopMonitoring() {
        isMonitoring = false
    }
}
