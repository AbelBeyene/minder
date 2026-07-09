package com.example.minder

import android.app.Service
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import io.flutter.Log

/**
 * Foreground service that manages app blocking logic
 * Runs continuously to monitor app usage and trigger blocks
 */
class AppBlockerService : Service() {
    companion object {
        private const val TAG = "AppBlockerService"
        private const val CHANNEL_ID = "app_blocker_channel"
        private const val NOTIFICATION_ID = 1001
    }

    private var usageMonitoringService: UsageMonitoringService? = null

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "AppBlockerService created")
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "AppBlockerService started")

        // Start as foreground service with notification
        val notification = createNotification()
        startForeground(NOTIFICATION_ID, notification)

        // Start usage monitoring
        startUsageMonitoring()

        return START_STICKY
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "AppBlockerService destroyed")
        stopUsageMonitoring()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name = "App Blocker"
            val descriptionText = "Monitoring app usage"
            val importance = NotificationManager.IMPORTANCE_LOW
            val channel = NotificationChannel(CHANNEL_ID, name, importance).apply {
                description = descriptionText
            }

            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager?.createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Scroll Blocker")
            .setContentText("Monitoring app usage")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    private fun startUsageMonitoring() {
        Log.d(TAG, "Starting usage monitoring")
        usageMonitoringService = UsageMonitoringService(this)
        usageMonitoringService?.startMonitoring()
    }

    private fun stopUsageMonitoring() {
        Log.d(TAG, "Stopping usage monitoring")
        usageMonitoringService?.stopMonitoring()
        usageMonitoringService = null
    }
}
