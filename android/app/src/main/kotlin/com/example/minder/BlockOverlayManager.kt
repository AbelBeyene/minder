package com.example.minder

import android.app.Service
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.TextView
import io.flutter.Log

/**
 * Service that manages the block overlay
 * Shows full-screen overlay when app usage limit is reached
 */
class BlockOverlayManager : Service() {
    companion object {
        private const val TAG = "BlockOverlayManager"
        private var overlayView: View? = null
        private var windowManager: WindowManager? = null
    }

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "BlockOverlayManager created")
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "BlockOverlayManager started")
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "BlockOverlayManager destroyed")
        hideOverlay()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    /**
     * Show block overlay for specified app
     */
    fun showOverlay(appName: String, overrideDurationSeconds: Int) {
        Log.d(TAG, "Showing overlay for $appName")

        if (overlayView != null) {
            hideOverlay()
        }

        try {
            // Create overlay view
            overlayView = createOverlayView(appName, overrideDurationSeconds)

            // Configure window manager params
            val params = WindowManager.LayoutParams().apply {
                type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                } else {
                    @Suppress("DEPRECATION")
                    WindowManager.LayoutParams.TYPE_PHONE
                }
                format = PixelFormat.TRANSLUCENT
                flags = WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                        WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
                width = WindowManager.LayoutParams.MATCH_PARENT
                height = WindowManager.LayoutParams.MATCH_PARENT
                gravity = Gravity.START or Gravity.TOP
            }

            windowManager?.addView(overlayView, params)
        } catch (e: Exception) {
            Log.e(TAG, "Error showing overlay", e)
        }
    }

    /**
     * Hide the block overlay
     */
    fun hideOverlay() {
        Log.d(TAG, "Hiding overlay")
        try {
            if (overlayView != null && windowManager != null) {
                windowManager?.removeView(overlayView)
                overlayView = null
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error hiding overlay", e)
        }
    }

    /**
     * Create the overlay view layout
     */
    private fun createOverlayView(appName: String, overrideDurationSeconds: Int): View {
        val inflater = LayoutInflater.from(this)
        val view = inflater.inflate(
            android.R.layout.simple_list_item_1,
            null
        ) // Fallback to simple layout

        // Create a more complex overlay programmatically
        val container = android.widget.FrameLayout(this).apply {
            setBackgroundColor(android.graphics.Color.BLACK)
            layoutParams = android.widget.FrameLayout.LayoutParams(
                android.widget.FrameLayout.LayoutParams.MATCH_PARENT,
                android.widget.FrameLayout.LayoutParams.MATCH_PARENT
            )
        }

        val textView = TextView(this).apply {
            text = "Time's up!\n$appName"
            textSize = 32f
            setTextColor(android.graphics.Color.WHITE)
            gravity = Gravity.CENTER
            layoutParams = android.widget.FrameLayout.LayoutParams(
                android.widget.FrameLayout.LayoutParams.MATCH_PARENT,
                android.widget.FrameLayout.LayoutParams.MATCH_PARENT,
                Gravity.CENTER
            )
        }

        container.addView(textView)
        return container
    }
}
