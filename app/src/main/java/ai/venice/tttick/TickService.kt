package ai.venice.tttick

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Path
import android.graphics.Rect
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import androidx.core.app.NotificationCompat
import kotlin.random.Random

class TickService : AccessibilityService() {

    companion object {
        const val PREFS = "tttick_prefs"
        const val KEY_MODE = "mode"
        const val KEY_CPM = "cpm"
        const val KEY_MAX = "max_actions"
        const val KEY_AUTOSCROLL = "autoscroll"
        const val KEY_HUMAN = "human"
        const val MODE_FOLLOW = "follow"
        const val MODE_UNFOLLOW = "unfollow"
        const val ACTION_STOP = "ai.venice.tttick.STOP"

        private const val CHANNEL = "tttick"
        private const val NOTIF_ID = 42

        val TIKTOK = setOf(
            "com.zhiliaoapp.musically",
            "com.ss.android.ugc.trill",
            "com.zhiliaoapp.musically.go"
        )

        @Volatile var instance: TickService? = null
        @Volatile var isRunning: Boolean = false
    }

    private val handler = Handler(Looper.getMainLooper())
    private lateinit var prefs: SharedPreferences

    private var mode = MODE_FOLLOW
    private var cpm = 400
    private var maxActions = 0
    private var autoScroll = true
    private var human = true

    private var actions = 0
    private var lastSignature = ""
    private var lastClickAt = 0L
    private var lastScrollAt = 0L
    private var screenH = 0
    private var lastNotified = 0

    private val loop = object : Runnable {
        override fun run() {
            if (isRunning) tick()
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        prefs = getSharedPreferences(PREFS, MODE_PRIVATE)
        createChannel()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) = Unit

    override fun onInterrupt() {
        stopRun()
    }

    override fun onDestroy() {
        instance = null
        stopRun()
        super.onDestroy()
    }

    fun startRun() {
        if (isRunning) return
        prefs = getSharedPreferences(PREFS, MODE_PRIVATE)
        mode = prefs.getString(KEY_MODE, MODE_FOLLOW) ?: MODE_FOLLOW
        cpm = prefs.getInt(KEY_CPM, 400).coerceIn(30, 900)
        maxActions = prefs.getInt(KEY_MAX, 0)
        autoScroll = prefs.getBoolean(KEY_AUTOSCROLL, true)
        human = prefs.getBoolean(KEY_HUMAN, true)

        actions = 0
        lastNotified = 0
        lastSignature = ""
        lastClickAt = 0L
        lastScrollAt = 0L
        screenH = resources.displayMetrics.heightPixels

        isRunning = true
        showNotification()
        scheduleNext(400)
    }

    fun stopRun() {
        isRunning = false
        handler.removeCallbacksAndMessages(null)
        val manager = getSystemService(NOTIFICATION_SERVICE) as? NotificationManager
        try {
            manager?.cancel(NOTIF_ID)
        } catch (_: SecurityException) {
        }
    }

    private fun scheduleNext(extra: Long = 0) {
        handler.removeCallbacks(loop)
        if (!isRunning) return
        handler.postDelayed(loop, extra + nextDelay())
    }

    private fun nextDelay(): Long {
        val base = 60_000L / cpm
        if (!human) return base
        val low = (base * 0.7).toLong().coerceAtLeast(40L)
        val high = (base * 1.4).toLong() + 1
        return Random.nextLong(low, high)
    }

    private fun tick() {
        val root = rootInActiveWindow
        val pkg = root?.packageName?.toString()
        if (root == null || pkg == null || !TIKTOK.contains(pkg)) {
            scheduleNext(350)
            return
        }

        val targets = targets(root, true, false)
        if (targets.isEmpty()) {
            doScroll()
            return
        }

        val node = pick(targets)
        if (!click(node)) {
            scheduleNext()
            return
        }

        if (!bumpAction()) return

        if (mode == MODE_UNFOLLOW) {
            handler.removeCallbacks(loop)
            handler.postDelayed({ confirmPhase(0) }, 260)
        } else {
            scheduleNext()
        }
    }

    private fun confirmPhase(depth: Int) {
        if (!isRunning) return
        val root = rootInActiveWindow
        if (root != null) {
            val matches = targets(root, false, true)
            if (matches.isNotEmpty()) {
                click(matches[0])
                scheduleNext(140)
                return
            }
        }
        if (depth < 8) {
            handler.postDelayed({ confirmPhase(depth + 1) }, 180)
        } else {
            scheduleNext()
        }
    }

    private fun bumpAction(): Boolean {
        actions++
        if (actions == 1 || actions - lastNotified >= 10) {
            lastNotified = actions
            showNotification()
        }
        if (maxActions > 0 && actions >= maxActions) {
            stopRun()
            return false
        }
        return true
    }

    private fun pick(list: List<AccessibilityNodeInfo>): AccessibilityNodeInfo {
        if (SystemClock.uptimeMillis() - lastClickAt < 900) {
            for (node in list) {
                if (signatureOf(node) != lastSignature) return node
            }
        }
        return list[0]
    }

    private fun click(node: AccessibilityNodeInfo): Boolean {
        val bounds = Rect()
        node.getBoundsInScreen(bounds)
        lastSignature = signatureOf(node)
        lastClickAt = SystemClock.uptimeMillis()

        if (node.performAction(AccessibilityNodeInfo.ACTION_CLICK)) return true

        if (!bounds.isEmpty) {
            val path = Path()
            path.moveTo(bounds.exactCenterX(), bounds.exactCenterY())
            val gesture = GestureDescription.Builder()
                .addStroke(GestureDescription.StrokeDescription(path, 0, 60))
                .build()
            dispatchGesture(gesture, null, null)
            return true
        }
        return false
    }

    private fun signatureOf(node: AccessibilityNodeInfo): String {
        val bounds = Rect()
        node.getBoundsInScreen(bounds)
        val label = node.text ?: node.contentDescription
        return bounds.left.toString() + ":" + bounds.top + ":" + label
    }

    private fun doScroll() {
        if (!autoScroll) {
            scheduleNext(400)
            return
        }
        val now = SystemClock.uptimeMillis()
        if (now - lastScrollAt < 900) {
            scheduleNext(300)
            return
        }
        lastScrollAt = now

        val width = resources.displayMetrics.widthPixels
        val height = resources.displayMetrics.heightPixels
        val path = Path()
        path.moveTo(width / 2f, height * 0.78f)
        path.lineTo(width / 2f, height * 0.34f)
        val gesture = GestureDescription.Builder()
            .addStroke(GestureDescription.StrokeDescription(path, 0, 320))
            .build()
        dispatchGesture(gesture, null, null)
        scheduleNext(750)
    }

    private fun matches(label: String): Boolean {
        if (mode == MODE_FOLLOW) {
            return label == "follow" || label == "follow back" ||
                label.startsWith("follow ") || label.startsWith("follow back ")
        }
        return label == "following" || label == "friends" || label == "mutual friends" ||
            label.startsWith("following ") || label.startsWith("friends ")
    }

    private fun matchesConfirm(label: String): Boolean =
        label == "unfollow" || label.startsWith("unfollow ")

    private fun targets(
        root: AccessibilityNodeInfo,
        filterTop: Boolean,
        confirmOnly: Boolean
    ): List<AccessibilityNodeInfo> {
        val found = ArrayList<AccessibilityNodeInfo>()
        val seen = HashSet<String>()
        val stack = ArrayDeque<AccessibilityNodeInfo>()
        stack.add(root)

        while (stack.isNotEmpty()) {
            val node = stack.removeLast()
            val raw = node.text ?: node.contentDescription
            val label = if (raw == null) "" else raw.toString().trim().lowercase()

            val hit = if (confirmOnly) matchesConfirm(label) else matches(label)
            if (label.isNotEmpty() && hit) {
                val clickable = clickableAncestor(node)
                if (clickable != null) {
                    val bounds = Rect()
                    clickable.getBoundsInScreen(bounds)
                    val key = bounds.left.toString() + ":" + bounds.top + ":" + bounds.bottom
                    if (!bounds.isEmpty && seen.add(key)) {
                        found.add(clickable)
                    }
                }
            }

            for (i in 0 until node.childCount) {
                node.getChild(i)?.let { stack.add(it) }
            }
        }

        if (found.isEmpty()) return found

        found.sortBy {
            val bounds = Rect()
            it.getBoundsInScreen(bounds)
            bounds.width().toLong() * bounds.height().toLong()
        }

        if (!filterTop || found.size <= 1) return found

        val threshold = screenH * 0.14f
        val lower = ArrayList<AccessibilityNodeInfo>()
        for (node in found) {
            val bounds = Rect()
            node.getBoundsInScreen(bounds)
            if (bounds.top > threshold) lower.add(node)
        }
        return if (lower.isEmpty()) found else lower
    }

    private fun clickableAncestor(node: AccessibilityNodeInfo): AccessibilityNodeInfo? {
        var current: AccessibilityNodeInfo? = node
        var depth = 0
        while (current != null && depth < 6) {
            if (current.isClickable && !current.isEditable) return current
            current = current.parent
            depth++
        }
        return null
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NOTIFICATION_SERVICE) as? NotificationManager ?: return
            val channel = NotificationChannel(
                CHANNEL, "Automation", NotificationManager.IMPORTANCE_LOW
            )
            channel.setShowBadge(false)
            manager.createNotificationChannel(channel)
        }
    }

    private fun showNotification() {
        if (!isRunning) return
        val manager = getSystemService(NOTIFICATION_SERVICE) as? NotificationManager ?: return
        val stop = PendingIntent.getBroadcast(
            this, 1,
            Intent(this, StopReceiver::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val word = if (mode == MODE_FOLLOW) "Following" else "Unfollowing"
        val notification: Notification = NotificationCompat.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat)
            .setContentTitle("TTTick is running")
            .setContentText(word + " · " + actions + " actions")
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .addAction(0, "STOP", stop)
            .build()
        try {
            manager.notify(NOTIF_ID, notification)
        } catch (_: SecurityException) {
        }
    }
}
