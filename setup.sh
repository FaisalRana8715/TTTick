#!/usr/bin/env bash
# TTTick — one-file project generator
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

mkdir -p app/src/main/java/ai/venice/tttick \
         app/src/main/res/layout app/src/main/res/values \
         app/src/main/res/xml app/src/main/res/drawable \
         app/src/main/res/mipmap-anydpi-v26 .github/workflows

# ---------------- Gradle ----------------
cat > settings.gradle.kts <<'EOF'
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositories { google(); mavenCentral() }
}
rootProject.name = "TTTick"
include(":app")
EOF

cat > build.gradle.kts <<'EOF'
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
kotlin.code.style=official
EOF

cat > .gitignore <<'EOF'
.gradle/
build/
app/build/
local.properties
.idea/
*.iml
*.hprof
EOF

cat > app/proguard-rules.pro <<'EOF'
-keep class ai.venice.tttick.** { *; }
EOF

cat > app/build.gradle.kts <<'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "ai.venice.tttick"
    compileSdk = 35

    defaultConfig {
        applicationId = "ai.venice.tttick"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    buildFeatures { viewBinding = true }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
}
EOF

# ---------------- Manifest ----------------
cat > app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <queries>
        <package android:name="com.zhiliaoapp.musically" />
        <package android:name="com.ss.android.ugc.trill" />
        <package android:name="com.zhiliaoapp.musically.go" />
    </queries>

    <application
        android:allowBackup="true"
        android:icon="@mipmap/ic_launcher"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:label="@string/app_name"
        android:supportsRtl="true"
        android:theme="@style/Theme.TTTick">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".TickService"
            android:exported="false"
            android:label="@string/service_label"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService" />
            </intent-filter>
            <meta-data
                android:name="android.accessibilityservice"
                android:resource="@xml/accessibility_service_config" />
        </service>

        <receiver
            android:name=".StopReceiver"
            android:exported="false" />
    </application>
</manifest>
EOF

cat > app/src/main/res/xml/accessibility_service_config.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged|typeWindowContentChanged"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:accessibilityFlags="flagDefault|flagReportViewIds|flagIncludeNotImportantViews|flagRetrieveInteractiveWindows"
    android:canPerformGestures="true"
    android:canRetrieveWindowContent="true"
    android:notificationTimeout="50"
    android:description="@string/service_description"
    android:settingsActivity="ai.venice.tttick.MainActivity" />
EOF

# ---------------- Resources ----------------
cat > app/src/main/res/values/strings.xml <<'EOF'
<resources>
    <string name="app_name">TTTick</string>
    <string name="service_label">TTTick automation</string>
    <string name="service_description">Clicks follow and unfollow buttons inside TikTok. Only acts while TikTok is on screen.</string>
</resources>
EOF

cat > app/src/main/res/values/colors.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="bg">#0B0D10</color>
    <color name="surface">#15181D</color>
    <color name="surface2">#1D2228</color>
    <color name="accent">#25F4EE</color>
    <color name="onAccent">#00201F</color>
    <color name="pink">#FE2C55</color>
    <color name="text">#F2F5F7</color>
    <color name="muted">#8A939C</color>
    <color name="stroke">#262C33</color>
</resources>
EOF

cat > app/src/main/res/values/themes.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.TTTick" parent="Theme.Material3.Dark.NoActionBar">
        <item name="colorPrimary">@color/accent</item>
        <item name="colorOnPrimary">@color/onAccent</item>
        <item name="colorSecondary">@color/pink</item>
        <item name="colorOnSecondary">#FFFFFF</item>
        <item name="colorSurface">@color/surface</item>
        <item name="colorOnSurface">@color/text</item>
        <item name="colorSurfaceVariant">@color/surface2</item>
        <item name="colorOnSurfaceVariant">@color/muted</item>
        <item name="android:colorBackground">@color/bg</item>
        <item name="android:statusBarColor">@color/bg</item>
        <item name="android:navigationBarColor">@color/bg</item>
    </style>
</resources>
EOF

cat > app/src/main/res/drawable/ic_launcher_foreground.xml <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#25F4EE"
        android:pathData="M42,36 L54,24 L66,36 L60,36 L60,52 L48,52 L48,36 Z" />
    <path android:fillColor="#FE2C55"
        android:pathData="M42,72 L48,72 L48,56 L60,56 L60,72 L66,72 L54,84 Z" />
</vector>
EOF

cat > app/src/main/res/drawable/ic_stat.xml <<'EOF'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="#FFFFFF"
        android:pathData="M7,4 L12,0.5 L17,4 L14.5,4 L14.5,10 L9.5,10 L9.5,4 Z" />
    <path android:fillColor="#FFFFFF"
        android:pathData="M7,20 L9.5,20 L9.5,14 L14.5,14 L14.5,20 L17,20 L12,23.5 Z" />
</vector>
EOF

cat > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/bg" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF

cp app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml

# ---------------- Layout ----------------
cat > app/src/main/res/layout/activity_main.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg"
    android:fillViewport="true"
    android:fitsSystemWindows="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="20dp">

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:text="TTTick"
            android:textColor="@color/text"
            android:textSize="30sp"
            android:textStyle="bold" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="4dp"
            android:text="Bulk follow &amp; unfollow, hands free."
            android:textColor="@color/muted"
            android:textSize="14sp" />

        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="20dp"
            app:cardBackgroundColor="@color/surface"
            app:cardCornerRadius="20dp"
            app:cardElevation="0dp"
            app:strokeColor="@color/stroke"
            app:strokeWidth="1dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="horizontal"
                android:gravity="center_vertical"
                android:padding="16dp">

                <TextView
                    android:id="@+id/statusDot"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="●"
                    android:textColor="@color/pink"
                    android:textSize="18sp" />

                <TextView
                    android:id="@+id/statusText"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:layout_marginStart="10dp"
                    android:text="Accessibility service is OFF"
                    android:textColor="@color/text"
                    android:textSize="14sp" />

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/enableButton"
                    style="@style/Widget.Material3.Button.TonalButton"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="Enable"
                    android:textSize="13sp" />
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="24dp"
            android:text="MODE"
            android:textColor="@color/muted"
            android:textSize="11sp" />

        <com.google.android.material.button.MaterialButtonToggleGroup
            android:id="@+id/modeToggle"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="8dp"
            app:singleSelection="true"
            app:selectionRequired="true">

            <com.google.android.material.button.MaterialButton
                android:id="@+id/modeFollow"
                style="@style/Widget.Material3.Button.OutlinedButton"
                android:layout_width="0dp"
                android:layout_height="52dp"
                android:layout_weight="1"
                android:text="Follow"
                android:textSize="15sp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/modeUnfollow"
                style="@style/Widget.Material3.Button.OutlinedButton"
                android:layout_width="0dp"
                android:layout_height="52dp"
                android:layout_weight="1"
                android:text="Unfollow"
                android:textSize="15sp" />
        </com.google.android.material.button.MaterialButtonToggleGroup>

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="24dp"
            android:text="SPEED"
            android:textColor="@color/muted"
            android:textSize="11sp" />

        <TextView
            android:id="@+id/speedLabel"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="6dp"
            android:text="400 clicks / minute"
            android:textColor="@color/accent"
            android:textSize="16sp"
            android:textStyle="bold" />

        <com.google.android.material.slider.Slider
            android:id="@+id/speedSlider"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:valueFrom="60"
            android:valueTo="600"
            android:stepSize="10"
            android:value="400"
            app:labelBehavior="gone" />

        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="16dp"
            app:cardBackgroundColor="@color/surface"
            app:cardCornerRadius="20dp"
            app:cardElevation="0dp"
            app:strokeColor="@color/stroke"
            app:strokeWidth="1dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:padding="8dp">

                <com.google.android.material.materialswitch.MaterialSwitch
                    android:id="@+id/autoScrollSwitch"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:padding="12dp"
                    android:checked="true"
                    android:text="Auto-scroll the list"
                    android:textColor="@color/text"
                    android:textSize="15sp" />

                <com.google.android.material.materialswitch.MaterialSwitch
                    android:id="@+id/humanSwitch"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:padding="12dp"
                    android:checked="true"
                    android:text="Human-like random timing"
                    android:textColor="@color/text"
                    android:textSize="15sp" />

                <com.google.android.material.textfield.TextInputLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_margin="12dp"
                    android:hint="Stop after N actions (0 = unlimited)"
                    app:boxBackgroundColor="@color/surface2"
                    app:boxBackgroundMode="filled">

                    <com.google.android.material.textfield.TextInputEditText
                        android:id="@+id/maxActionsInput"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:inputType="number"
                        android:text="0"
                        android:textColor="@color/text" />
                </com.google.android.material.textfield.TextInputLayout>
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>

        <com.google.android.material.card.MaterialCardView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="16dp"
            app:cardBackgroundColor="@color/surface"
            app:cardCornerRadius="20dp"
            app:cardElevation="0dp"
            app:strokeColor="@color/stroke"
            app:strokeWidth="1dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:padding="16dp">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="HOW TO USE"
                    android:textColor="@color/muted"
                    android:textSize="11sp" />

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:lineSpacingExtra="5dp"
                    android:text="1. Enable the accessibility service&#10;2. Pick a mode and press START&#10;3. Open TikTok and go to the list&#10;4. For follow: open any account's Followers&#10;5. For unfollow: open Following on your own profile"
                    android:textColor="@color/text"
                    android:textSize="14sp" />
            </LinearLayout>
        </com.google.android.material.card.MaterialCardView>

        <com.google.android.material.button.MaterialButton
            android:id="@+id/actionButton"
            android:layout_width="match_parent"
            android:layout_height="62dp"
            android:layout_marginTop="20dp"
            android:text="START"
            android:textSize="18sp"
            android:textStyle="bold"
            android:textColor="@color/onAccent"
            app:backgroundTint="@color/accent"
            app:cornerRadius="18dp" />

        <com.google.android.material.button.MaterialButton
            android:id="@+id/openTikTok"
            style="@style/Widget.Material3.Button.TextButton"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="4dp"
            android:text="Open TikTok" />

        <TextView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="8dp"
            android:layout_marginBottom="24dp"
            android:text="Clicks fire fast. If TikTok starts throttling, lower the speed to around 200–250 per minute."
            android:textColor="@color/muted"
            android:textSize="12sp" />
    </LinearLayout>
</ScrollView>
EOF

# ---------------- Kotlin ----------------
cat > app/src/main/java/ai/venice/tttick/StopReceiver.kt <<'EOF'
package ai.venice.tttick

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class StopReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        TickService.instance?.stopRun()
    }
}
EOF

cat > app/src/main/java/ai/venice/tttick/MainActivity.kt <<'EOF'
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
EOF

cat > app/src/main/java/ai/venice/tttick/TickService.kt <<'EOF'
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
EOF

# ---------------- CI ----------------
cat > .github/workflows/build.yml <<'EOF'
name: Build APK

on:
  push:
    branches: [ main, master ]
  workflow_dispatch:

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v5
        with:
          distribution: temurin
          java-version: '17'

      - uses: android-actions/setup-android@v3

      - uses: gradle/actions/setup-gradle@v4
        with:
          gradle-version: '8.9'

      - name: Build debug APK
        run: gradle assembleDebug --no-daemon --stacktrace

      - uses: actions/upload-artifact@v4
        with:
          name: TTTick-apk
          path: app/build/outputs/apk/debug/*.apk
          if-no-files-found: error
EOF

cat > README.md <<'EOF'
# TTTick

Bulk follow / unfollow automation for TikTok, driven by an Android AccessibilityService.

## Build

Push to `main`. The Actions workflow builds `TTTick-apk` as a downloadable artifact.

## Use

1. Install the APK and open TTTick.
2. Enable the "TTTick automation" accessibility service.
3. Pick Follow or Unfollow, set a speed, press START.
4. Open TikTok: an account's Followers list (follow) or Following on your own profile (unfollow).

The service only clicks while TikTok is on screen. Stop it from the notification or the app.
EOF

echo "Files generated."

if git rev-parse --git-dir >/dev/null 2>&1; then
  git add -A
  git commit -m "TTTick app" >/dev/null 2>&1 || true
  git push >/dev/null 2>&1 && echo "Pushed." || echo "Commit created — push manually."
fi

echo "Next: Actions tab -> Build APK -> download the artifact."
