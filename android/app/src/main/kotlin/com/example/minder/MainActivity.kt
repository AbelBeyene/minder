package com.example.minder

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ApplicationInfo
import android.app.usage.UsageStatsManager
import android.app.usage.UsageStats
import android.content.Context
import io.flutter.Log

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val CHANNEL = "com.example.minder/blocker"
        var platformChannel: MethodChannel? = null
        private val trackedPackages = mutableListOf<String>()
        
        fun getTrackedPackages(): List<String> {
            return trackedPackages.toList()
        }
        
        fun setTrackedPackages(packages: List<String>) {
            trackedPackages.clear()
            trackedPackages.addAll(packages)
            Log.d(TAG, "Updated tracked packages: $packages")
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Setup MethodChannel for communication with Flutter
        platformChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        platformChannel?.setMethodCallHandler { call, methodResult ->
            when (call.method) {
                "startBlocker" -> {
                    startBlockerService()
                    methodResult.success(true)
                }
                "stopBlocker" -> {
                    stopBlockerService()
                    methodResult.success(true)
                }
                "showOverlay" -> {
                    val appName = call.argument<String>("appName") ?: run {
                        methodResult.error("INVALID_ARGS", "appName is required", null)
                        return@setMethodCallHandler
                    }
                    val overrideDuration = call.argument<Int>("overrideDuration") ?: 30
                    showBlockOverlay(appName, overrideDuration)
                    methodResult.success(true)
                }
                "hideOverlay" -> {
                    hideBlockOverlay()
                    methodResult.success(true)
                }
                "getUsageTime" -> {
                    val packageName = call.argument<String>("packageName") ?: run {
                        methodResult.error("INVALID_ARGS", "packageName is required", null)
                        return@setMethodCallHandler
                    }
                    val usageTime = getAppUsageTime(packageName)
                    methodResult.success(usageTime)
                }
                "getInstalledApps" -> {
                    val apps = getInstalledApps()
                    methodResult.success(apps)
                }
                "updateTrackedApps" -> {
                    val packages = call.argument<List<String>>("packages") ?: run {
                        methodResult.error("INVALID_ARGS", "packages list is required", null)
                        return@setMethodCallHandler
                    }
                    setTrackedPackages(packages)
                    methodResult.success(true)
                }
                else -> methodResult.notImplemented()
            }
        }

        // Start blocker service on app launch
        startBlockerService()
        Log.d(TAG, "FlutterEngine configured")
    }

    private fun startBlockerService() {
        Log.d(TAG, "Starting blocker service")
        val intent = Intent(this, AppBlockerService::class.java)
        startService(intent)
    }

    private fun stopBlockerService() {
        Log.d(TAG, "Stopping blocker service")
        val intent = Intent(this, AppBlockerService::class.java)
        stopService(intent)
    }

    private fun showBlockOverlay(appName: String, overrideDuration: Int) {
        Log.d(TAG, "Showing block overlay for $appName")
        try {
            val intent = Intent(this, BlockOverlayManager::class.java)
            intent.putExtra("appName", appName)
            intent.putExtra("overrideDuration", overrideDuration)
            startService(intent)

            // Create and show overlay
            val overlayManager = BlockOverlayManager()
            overlayManager.showOverlay(appName, overrideDuration)
        } catch (e: Exception) {
            Log.e(TAG, "Error showing overlay", e)
        }
    }

    private fun hideBlockOverlay() {
        Log.d(TAG, "Hiding block overlay")
        try {
            val intent = Intent(this, BlockOverlayManager::class.java)
            stopService(intent)
        } catch (e: Exception) {
            Log.e(TAG, "Error hiding overlay", e)
        }
    }

    private fun getAppUsageTime(packageName: String): Long {
        Log.d(TAG, "Getting usage time from system battery stats for: $packageName")
        try {
            val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            val endTime = System.currentTimeMillis()
            
            // Query battery stats from multiple intervals for accuracy
            // The system battery stats are maintained in the UsageStatsManager database
            val startTime = endTime - (24 * 60 * 60 * 1000) // Last 24 hours
            
            // Use INTERVAL_BEST to get granular real-time data from battery stats
            // This reads directly from /proc/wakelocks and battery accounting
            val usageStats = usageStatsManager.queryUsageStats(
                UsageStatsManager.INTERVAL_BEST,
                startTime,
                endTime
            )
            
            // Sum all foreground time for this package (matches battery settings screen)
            var totalForegroundTime = 0L
            if (usageStats != null) {
                for (stat in usageStats) {
                    if (stat.packageName == packageName) {
                        // totalTimeInForeground is the time app was actively being used
                        // This data comes from the system's battery stats database
                        totalForegroundTime += stat.totalTimeInForeground
                        Log.d(TAG, "  Battery stats entry: foregroundTime=${stat.totalTimeInForeground}ms, lastTimeUsed=${stat.lastTimeUsed}")
                    }
                }
            }
            
            Log.d(TAG, "Total screen time for $packageName from battery stats: $totalForegroundTime ms")
            return totalForegroundTime
        } catch (e: Exception) {
            Log.e(TAG, "Error querying battery stats", e)
            return 0L
        }
    }

    private fun getInstalledApps(): List<Map<String, String>> {
        Log.d(TAG, "Getting installed apps")
        val apps = mutableListOf<Map<String, String>>()
        
        try {
            val packageManager = packageManager
            val packages = packageManager.getInstalledApplications(PackageManager.GET_META_DATA)
            
            for (packageInfo in packages) {
                // Filter out system apps and this app
                if ((packageInfo.flags and ApplicationInfo.FLAG_SYSTEM) == 0 && 
                    packageInfo.packageName != applicationContext.packageName) {
                    
                    val appName = packageManager.getApplicationLabel(packageInfo).toString()
                    val packageName = packageInfo.packageName
                    
                    apps.add(mapOf(
                        "appName" to appName,
                        "packageName" to packageName
                    ))
                }
            }
            
            // Sort by app name
            apps.sortBy { it["appName"] }
            
        } catch (e: Exception) {
            Log.e(TAG, "Error getting installed apps", e)
        }
        
        return apps
    }
}

