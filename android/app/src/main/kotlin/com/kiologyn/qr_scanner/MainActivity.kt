package com.kiologyn.qr_scanner

import android.app.KeyguardManager
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.wifi.WifiNetworkSuggestion
import android.os.Build
import android.os.Bundle
import android.provider.CalendarContract
import android.provider.ContactsContract
import android.provider.Settings
import android.service.quicksettings.TileService
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Системные экраны, которые открываются интентами без лишних разрешений:
 * добавление Wi-Fi, контакта и события календаря. Плюс сигнал во Flutter,
 * когда приложение уже открыто, а пользователь нажал плитку в шторке.
 *
 * Поверх экрана блокировки (ярлык на нём, плитка) сканер открывается, как
 * камера: showWhenLocked в манифесте, чтобы окно появилось сразу при холодном
 * старте. Когда экран гаснет, окно снова прячется за блокировку, а Flutter
 * возвращается к сканеру. Всё, кроме сканирования, сначала просит
 * разблокировку (метод unlock). В настройках это можно выключить: тогда
 * приложение сразу просит снять блокировку.
 *
 * Канал qr_scanner/settings отдаёт экрану настроек состояние экрана
 * блокировки, ярлыка HyperOS (LockScreenShortcut) и Shizuku (ShizukuGrant).
 */
class MainActivity : FlutterActivity() {
    companion object {
        const val EXTRA_OPEN_SCANNER = "open_scanner"
        private const val PREFS = "settings"
        private const val PREF_SHOW_OVER_LOCK = "show_over_lock"
    }

    private val prefs by lazy { getSharedPreferences(PREFS, MODE_PRIVATE) }

    private fun showOverLockEnabled() = prefs.getBoolean(PREF_SHOW_OVER_LOCK, true)

    /**
     * Показаться поверх блокировки или, если это выключено в настройках,
     * сразу попросить её снять.
     */
    private fun applyLockScreenMode() {
        val enabled = showOverLockEnabled()
        showOverLockScreen(enabled)
        if (enabled || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val keyguard = getSystemService(KeyguardManager::class.java)
        if (keyguard?.isKeyguardLocked == true) keyguard.requestDismissKeyguard(this, null)
    }

    private var channel: MethodChannel? = null

    private val screenOffReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            showOverLockScreen(false)
            channel?.invokeMethod("screenOff", null)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applyLockScreenMode()
        LockScreenShortcut.sync(this, restore = LockScreenShortcut.inBootWindow())
        val filter = IntentFilter(Intent.ACTION_SCREEN_OFF)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(screenOffReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(screenOffReceiver, filter)
        }
    }

    override fun onDestroy() {
        unregisterReceiver(screenOffReceiver)
        super.onDestroy()
    }

    /** Показывать ли окно поверх экрана блокировки. */
    private fun showOverLockScreen(show: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(show)
        } else {
            @Suppress("DEPRECATION")
            val flag = WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED
            if (show) window.addFlags(flag) else window.clearFlags(flag)
        }
    }

    /** Просит снять блокировку; true, если телефон разблокирован. */
    private fun requestUnlock(result: MethodChannel.Result) {
        val keyguard = getSystemService(KeyguardManager::class.java)
        if (keyguard == null || !keyguard.isKeyguardLocked) {
            result.success(true)
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            result.success(false)
            return
        }
        keyguard.requestDismissKeyguard(this, object : KeyguardManager.KeyguardDismissCallback() {
            override fun onDismissSucceeded() {
                result.success(true)
            }

            override fun onDismissCancelled() {
                result.success(false)
            }

            override fun onDismissError() {
                result.success(false)
            }
        })
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // Приложение открыли заново (ярлык на экране блокировки, плитка, иконка):
        // снова можно показаться поверх блокировки.
        applyLockScreenMode()
        if (intent.getBooleanExtra(EXTRA_OPEN_SCANNER, false) ||
            intent.action == TileService.ACTION_QS_TILE_PREFERENCES
        ) {
            // Закрыть форму, фото или историю и вернуться к камере.
            channel?.invokeMethod("openScanner", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qr_scanner/settings")
            .setMethodCallHandler(::onSettingsCall)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qr_scanner/intents")
        channel!!.setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "addWifi" -> result.success(addWifi(call))
                        "insertContact" -> result.success(insertContact(call))
                        "insertEvent" -> result.success(insertEvent(call))
                        "unlock" -> requestUnlock(result)
                        else -> result.notImplemented()
                    }
                } catch (e: ActivityNotFoundException) {
                    result.success(false)
                } catch (e: Exception) {
                    result.error("intent_failed", e.message, null)
                }
            }
    }

    private fun onSettingsCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "get" -> result.success(
                mapOf(
                    "showOverLock" to showOverLockEnabled(),
                    "xiaomi" to MiuiPermissions.isXiaomi(),
                    "lockPermission" to
                        MiuiPermissions.allowed(this, MiuiPermissions.OP_SHOW_WHEN_LOCKED),
                    "autostart" to MiuiPermissions.allowed(this, MiuiPermissions.OP_AUTOSTART),
                    "shortcutSupported" to LockScreenShortcut.supported(this),
                    "canWriteSettings" to LockScreenShortcut.canWrite(this),
                    "shortcutCorner" to LockScreenShortcut.corner(this),
                    "shizuku" to ShizukuGrant.status(this),
                ),
            )
            "setShowOverLock" -> {
                val enabled = call.arguments as? Boolean ?: true
                prefs.edit().putBoolean(PREF_SHOW_OVER_LOCK, enabled).apply()
                showOverLockScreen(enabled)
                result.success(null)
            }
            "setShortcutCorner" ->
                result.success(LockScreenShortcut.setCorner(this, call.arguments as? String))
            "grantWithShizuku" -> ShizukuGrant.grant(this) { result.success(it) }
            "openLockPermission" -> {
                MiuiPermissions.openPermissionEditor(this)
                result.success(null)
            }
            "openAutostart" -> {
                MiuiPermissions.openAutostart(this)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun addWifi(call: MethodCall): Boolean {
        val ssid = call.argument<String>("ssid") ?: return false
        val password = call.argument<String>("password")
        val security = call.argument<String>("security") ?: "wpa"
        val hidden = call.argument<Boolean>("hidden") ?: false

        // Android 11+: системный диалог «Сохранить сеть?».
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && security != "wep") {
            val builder = WifiNetworkSuggestion.Builder().setSsid(ssid).setIsHiddenSsid(hidden)
            if (!password.isNullOrEmpty()) {
                when (security) {
                    "wpa3" -> builder.setWpa3Passphrase(password)
                    else -> builder.setWpa2Passphrase(password)
                }
            }
            val intent = Intent(Settings.ACTION_WIFI_ADD_NETWORKS).putParcelableArrayListExtra(
                Settings.EXTRA_WIFI_NETWORK_LIST,
                arrayListOf(builder.build()),
            )
            startActivity(intent)
            return true
        }
        // Старые версии и WEP: открываем настройки Wi-Fi, пароль пользователь вставит сам.
        startActivity(Intent(Settings.ACTION_WIFI_SETTINGS))
        return false
    }

    private fun insertContact(call: MethodCall): Boolean {
        val intent = Intent(ContactsContract.Intents.Insert.ACTION).apply {
            type = ContactsContract.RawContacts.CONTENT_TYPE
            call.argument<String>("name")?.let { putExtra(ContactsContract.Intents.Insert.NAME, it) }
            call.argument<String>("organization")?.let { putExtra(ContactsContract.Intents.Insert.COMPANY, it) }
            call.argument<String>("title")?.let { putExtra(ContactsContract.Intents.Insert.JOB_TITLE, it) }
            call.argument<String>("address")?.let { putExtra(ContactsContract.Intents.Insert.POSTAL, it) }
            call.argument<String>("note")?.let { putExtra(ContactsContract.Intents.Insert.NOTES, it) }
            val phones = call.argument<List<String>>("phones").orEmpty()
            phones.getOrNull(0)?.let { putExtra(ContactsContract.Intents.Insert.PHONE, it) }
            phones.getOrNull(1)?.let { putExtra(ContactsContract.Intents.Insert.SECONDARY_PHONE, it) }
            phones.getOrNull(2)?.let { putExtra(ContactsContract.Intents.Insert.TERTIARY_PHONE, it) }
            val emails = call.argument<List<String>>("emails").orEmpty()
            emails.getOrNull(0)?.let { putExtra(ContactsContract.Intents.Insert.EMAIL, it) }
            emails.getOrNull(1)?.let { putExtra(ContactsContract.Intents.Insert.SECONDARY_EMAIL, it) }
            emails.getOrNull(2)?.let { putExtra(ContactsContract.Intents.Insert.TERTIARY_EMAIL, it) }
        }
        startActivity(intent)
        return true
    }

    private fun insertEvent(call: MethodCall): Boolean {
        val intent = Intent(Intent.ACTION_INSERT).apply {
            data = CalendarContract.Events.CONTENT_URI
            call.argument<String>("title")?.let { putExtra(CalendarContract.Events.TITLE, it) }
            call.argument<String>("location")?.let { putExtra(CalendarContract.Events.EVENT_LOCATION, it) }
            call.argument<String>("description")?.let { putExtra(CalendarContract.Events.DESCRIPTION, it) }
            call.argument<Number>("begin")?.let {
                putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, it.toLong())
            }
            call.argument<Number>("end")?.let {
                putExtra(CalendarContract.EXTRA_EVENT_END_TIME, it.toLong())
            }
            putExtra(CalendarContract.EXTRA_EVENT_ALL_DAY, call.argument<Boolean>("allDay") ?: false)
        }
        startActivity(intent)
        return true
    }
}
