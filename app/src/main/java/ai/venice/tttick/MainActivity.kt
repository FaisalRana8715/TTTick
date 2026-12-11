package ai.venice.tttick

import android.Manifest
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.ColorStateList
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import ai.venice.tttick.databinding.ActivityMainBinding

class MainActivity : AppCompatActivity() {

    private lateinit var b: ActivityMainBinding
    private val ui = Handler(Looper.getMainLooper())

    private val notifPermission =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) { }

    private val refresher = object : Runnable {
        override fun run() {
            applyRunState(TickService.isRunning)
            ui.postDelayed(this, 1000)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        b = ActivityMainBinding.inflate(layoutInflater)
        setContentView(b.root)

        b.modeToggle.check(R.id.modeFollow)

        b.speedSlider.addOnChangeListener { _, value, _ ->
            val cpm = ((value / 10).toInt() * 10).coerceAtLeast(60)
            b.speedLabel.text = "$cpm clicks / minute"
        }

        b.enableButton.setOnClickListener {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        }

        b.openTikTok.setOnClickListener { launchTikTok() }

        b.actionButton.setOnClickListener { onMainAction() }
    }

    override fun onResume() {
        super.onResume()
        refreshStatus()
        ui.removeCallbacks(refresher)
        ui.post(refresher)
    }

    override fun onPause() {
        super.onPause()
        ui.removeCallbacks(refresher)
    }

    private fun refreshStatus() {
        val enabled = isServiceEnabled()
        b.statusDot.setTextColor(
            ContextCompat.getColor(this, if (enabled) R.color.accent else R.color.pink)
        )
        b.statusText.text =
            if (enabled) "Accessibility service is ON" else "Accessibility service is OFF"
        b.enableButton.isEnabled = !enabled
        b.enableButton.text = if (enabled) "Enabled" else "Enable"
        applyRunState(TickService.isRunning)
    }

    private fun applyRunState(running: Boolean) {
        if (running) {
            b.actionButton.text = "STOP"
            b.actionButton.backgroundTintList =
                ColorStateList.valueOf(ContextCompat.getColor(this, R.color.pink))
            b.actionButton.setTextColor(ContextCompat.getColor(this, R.color.text))
        } else {
            b.actionButton.text = "START"
            b.actionButton.backgroundTintList =
                ColorStateList.valueOf(ContextCompat.getColor(this, R.color.accent))
            b.actionButton.setTextColor(ContextCompat.getColor(this, R.color.onAccent))
        }
    }

    private fun onMainAction() {
        if (TickService.isRunning) {
            TickService.instance?.stopRun()
            applyRunState(false)
            return
        }

        if (!isServiceEnabled()) {
            toast("Turn on the TTTick accessibility service first")
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
            return
        }

        val service = TickService.instance
        if (service == null) {
            toast("Service not ready. Toggle it off and on in Accessibility settings.")
            return
        }

        saveConfig()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            notifPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
        }

        service.startRun()
        applyRunState(true)
        toast("Armed. Now open TikTok and go to the list.")
    }

    private fun saveConfig() {
        val cpm = ((b.speedSlider.value / 10).toInt() * 10).coerceAtLeast(60)
        val max = b.maxActionsInput.text?.toString()?.toIntOrNull() ?: 0
        getSharedPreferences(TickService.PREFS, MODE_PRIVATE).edit()
            .putString(
                TickService.KEY_MODE,
                if (b.modeToggle.checkedButtonId == R.id.modeUnfollow) TickService.MODE_UNFOLLOW
                else TickService.MODE_FOLLOW
            )
            .putInt(TickService.KEY_CPM, cpm)
            .putInt(TickService.KEY_MAX, max.coerceAtLeast(0))
            .putBoolean(TickService.KEY_AUTOSCROLL, b.autoScrollSwitch.isChecked)
            .putBoolean(TickService.KEY_HUMAN, b.humanSwitch.isChecked)
            .apply()
    }

    private fun isServiceEnabled(): Boolean {
        val raw = Settings.Secure.getString(
            contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        val short = ComponentName(this, TickService::class.java).flattenToShortString()
        val full = ComponentName(this, TickService::class.java).flattenToString()
        return raw.split(':').any { it.equals(short, true) || it.equals(full, true) }
    }

    private fun launchTikTok() {
        val intent = packageManager.getLaunchIntentForPackage("com.zhiliaoapp.musically")
            ?: packageManager.getLaunchIntentForPackage("com.ss.android.ugc.trill")
        if (intent != null) {
            startActivity(intent)
        } else {
            startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse("https://www.tiktok.com/download"))
            )
        }
    }

    private fun toast(msg: String) {
        Toast.makeText(this, msg, Toast.LENGTH_SHORT).show()
    }
}
