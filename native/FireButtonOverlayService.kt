package __PACKAGE__

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.View
import android.view.WindowManager

class FireButtonOverlayService : Service() {
    private var manager: WindowManager? = null
    private var marker: View? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == "STOP") {
            removeMarker()
            stopForeground(true)
            stopSelf()
            return START_NOT_STICKY
        }

        startForeground(732, notification())

        if (marker == null) {
            manager = getSystemService(WINDOW_SERVICE) as WindowManager
            marker = FireMarker()

            val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else WindowManager.LayoutParams.TYPE_PHONE

            val params = WindowManager.LayoutParams(
                82, 82, type,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT
            )
            params.gravity = Gravity.BOTTOM or Gravity.END
            params.x = 32
            params.y = 180
            manager?.addView(marker, params)
        }
        return START_STICKY
    }

    private fun notification(): Notification {
        val id = "noir_fire_visual"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                id, "NOIR BOOST Visual Fire Button",
                NotificationManager.IMPORTANCE_LOW
            )
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            Notification.Builder(this, id)
        else Notification.Builder(this)

        return builder.setContentTitle("NOIR BOOST")
            .setContentText("Visual Fire Button is active")
            .setSmallIcon(android.R.drawable.ic_menu_view)
            .setOngoing(true)
            .build()
    }

    private fun removeMarker() {
        marker?.let {
            try { manager?.removeView(it) } catch (_: Exception) {}
        }
        marker = null
    }

    override fun onDestroy() {
        removeMarker()
        super.onDestroy()
    }

    private inner class FireMarker : View(this@FireButtonOverlayService) {
        private val paint = Paint(Paint.ANTI_ALIAS_FLAG)

        override fun onDraw(canvas: Canvas) {
            super.onDraw(canvas)
            val cx = width / 2f
            val cy = height / 2f
            val radius = width * 0.40f

            paint.color = Color.argb(65, 255, 48, 48)
            paint.style = Paint.Style.FILL
            canvas.drawCircle(cx, cy, radius, paint)

            paint.color = Color.RED
            paint.style = Paint.Style.STROKE
            paint.strokeWidth = 3f
            canvas.drawCircle(cx, cy, radius, paint)

            paint.style = Paint.Style.FILL
            paint.color = Color.WHITE
            paint.textAlign = Paint.Align.CENTER
            paint.textSize = 17f
            paint.isFakeBoldText = true
            canvas.drawText("FIRE", cx, cy + 6f, paint)
        }
    }
}
