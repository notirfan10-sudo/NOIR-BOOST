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
class CrosshairOverlayService : Service() {
    private var windowManager: WindowManager? = null
    private var crosshairView: CrosshairView? = null
    private var design = 0
    private var color = 0xFF39FF14.toInt()
    private var opacity = 1f
    private var crosshairSize = 55f
    private var thickness = 2f

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == "STOP") {
            removeAllOverlays()
            stopForeground(true)
            stopSelf()
            return START_NOT_STICKY
        }

        startForeground(731, createNotification())

        design = intent?.getIntExtra("design", design) ?: design
        color = intent?.getIntExtra("color", color) ?: color
        opacity = intent?.getFloatExtra("opacity", opacity) ?: opacity
        crosshairSize = intent?.getFloatExtra("size", crosshairSize) ?: crosshairSize
        thickness = intent?.getFloatExtra("thickness", thickness) ?: thickness


        if (windowManager == null) {
            windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        }

        if (crosshairView == null) {
            crosshairView = CrosshairView(this)
            val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else WindowManager.LayoutParams.TYPE_PHONE

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                type,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT
            )
            params.gravity = Gravity.TOP or Gravity.START
            params.alpha = 0.8f
            windowManager?.addView(crosshairView, params)
        }

        crosshairView?.apply {
            this.design = this@CrosshairOverlayService.design.coerceIn(0, 6)
            crosshairColor = this@CrosshairOverlayService.color
            this.opacity = this@CrosshairOverlayService.opacity.coerceIn(0.1f, 1f)
            this.crosshairSize = this@CrosshairOverlayService.crosshairSize.coerceIn(20f, 100f)
            this.thickness = this@CrosshairOverlayService.thickness.coerceIn(1f, 6f)
            invalidate()
        }
        return START_STICKY
    }


    private fun createNotification(): Notification {
        val channelId = "noir_crosshair"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId, "NOIR BOOST Crosshair", NotificationManager.IMPORTANCE_LOW
            )
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            Notification.Builder(this, channelId)
        else Notification.Builder(this)

        return builder.setContentTitle("NOIR BOOST")
            .setContentText("Crosshair overlay is active")
            .setSmallIcon(android.R.drawable.ic_menu_view)
            .setOngoing(true)
            .build()
    }

    private fun removeAllOverlays() {
        crosshairView?.let {
            try { windowManager?.removeView(it) } catch (_: Exception) {}
        }
        crosshairView = null
    }

    override fun onDestroy() {
        removeAllOverlays()
        super.onDestroy()
    }
}

private class CrosshairView(context: android.content.Context) : View(context) {
    var design = 0
    var crosshairColor = Color.GREEN
    var opacity = 1f
    var crosshairSize = 55f
    var thickness = 2f

    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val density = resources.displayMetrics.density
        val cx = width / 2f
        val cy = height / 2f
        val r = crosshairSize / 2f

        paint.color = crosshairColor
        paint.alpha = (opacity * 255).toInt()
        paint.strokeWidth = thickness
        paint.strokeCap = Paint.Cap.ROUND
        paint.style = Paint.Style.STROKE

        fun line(x1: Float, y1: Float, x2: Float, y2: Float) {
            canvas.drawLine(x1, y1, x2, y2, paint)
        }

        when (design) {
            0 -> {
                line(cx-r, cy, cx-5, cy); line(cx+5, cy, cx+r, cy)
                line(cx, cy-r, cx, cy-5); line(cx, cy+5, cx, cy+r)
            }
            1 -> {
                line(cx-r, cy, cx-5, cy); line(cx+5, cy, cx+r, cy)
                line(cx, cy-r, cx, cy-5); line(cx, cy+5, cx, cy+r)
                paint.style = Paint.Style.FILL
                canvas.drawCircle(cx, cy, thickness*1.5f, paint)
            }
            2 -> canvas.drawCircle(cx, cy, r*.65f, paint)
            3 -> {
                canvas.drawCircle(cx, cy, r*.65f, paint)
                line(cx-r, cy, cx-r*.65f, cy); line(cx+r*.65f, cy, cx+r, cy)
                line(cx, cy-r, cx, cy-r*.65f); line(cx, cy+r*.65f, cx, cy+r)
            }
            4 -> {
                paint.style = Paint.Style.FILL
                for (dx in listOf(-1f, 1f))
                    for (dy in listOf(-1f, 1f))
                        canvas.drawCircle(cx+dx*r*.55f, cy+dy*r*.55f, thickness*1.5f, paint)
            }
            5 -> {
                val d = r*.65f
                line(cx-d, cy-d, cx-d, cy-d*.35f); line(cx-d, cy-d, cx-d*.35f, cy-d)
                line(cx+d, cy-d, cx+d, cy-d*.35f); line(cx+d, cy-d, cx+d*.35f, cy-d)
                line(cx-d, cy+d, cx-d, cy+d*.35f); line(cx-d, cy+d, cx-d*.35f, cy+d)
                line(cx+d, cy+d, cx+d, cy+d*.35f); line(cx+d, cy+d, cx+d*.35f, cy+d)
            }
            6 -> {
                line(cx-r, cy, cx+r, cy)
                line(cx, cy-r, cx, cy+r)
            }
        }
    }
}
