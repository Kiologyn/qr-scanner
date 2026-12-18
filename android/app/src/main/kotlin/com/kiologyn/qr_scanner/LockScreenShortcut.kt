package com.kiologyn.qr_scanner

import android.Manifest
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.SystemClock
import android.provider.Settings
import org.json.JSONObject

/**
 * Ярлык сканера в нижнем углу экрана блокировки HyperOS.
 *
 * HyperOS хранит эти ярлыки в Settings.Secure (keyguard_shortcut_left/right),
 * а редактор экрана блокировки предлагает только приложения из своего списка.
 * Ярлык на это приложение записывается через adb, но при каждой загрузке
 * SystemUI заменяет незнакомый ярлык пустым. Если приложению выдано
 * WRITE_SECURE_SETTINGS (только через adb: pm grant), оно помнит, в каком углу
 * стоит его ярлык, и в первые минуты после загрузки возвращает его туда.
 * Без разрешения и на других телефонах ничего не делает.
 */
object LockScreenShortcut {
    val KEYS = listOf("keyguard_shortcut_left", "keyguard_shortcut_right")

    private const val PREFS = "lock_screen_shortcut"
    private const val PREF_KEY = "key"

    /** Что стояло в углу (original_<ключ>) до первого размещения сканера. */
    private const val PREF_ORIGINAL = "original_"

    /** uniqueTag ярлыка, который сканер оставил во втором углу. */
    private const val PREF_OTHER_TAG = "other_tag"

    /** uniqueTag пустого ярлыка, которым SystemUI заменяет незнакомый. */
    private const val EMPTY_TAG = "empty_unique_tag"
    private const val TAG = "QR_SCANNER"
    private const val EMPTY_JSON =
        "{\"isAvailable\":true,\"isSystemDefault\":false,\"uniqueTag\":\"$EMPTY_TAG\"}"
    private const val LEFT = "left"
    private const val RIGHT = "right"

    /** Сколько после загрузки ждать сброса от SystemUI. */
    private const val BOOT_WINDOW_MS = 5 * 60 * 1000L

    fun inBootWindow() = SystemClock.elapsedRealtime() < BOOT_WINDOW_MS

    fun canWrite(context: Context) =
        context.checkSelfPermission(Manifest.permission.WRITE_SECURE_SETTINGS) ==
            PackageManager.PERMISSION_GRANTED

    /** Ярлык на MainActivity; номера ресурсов берутся из текущей сборки. */
    private fun shortcut(context: Context) = JSONObject().apply {
        put("action", Intent.ACTION_MAIN)
        put("iconId", "@${R.drawable.ic_qs_scan}")
        put("isAvailable", true)
        put("isSystemDefault", false)
        put("nameId", "@${R.string.app_name}")
        put("packageName", context.packageName)
        put("tag", TAG)
        put("targetClass", MainActivity::class.java.name)
        put("targetPackage", context.packageName)
        put("uniqueTag", "${context.packageName}-$TAG")
    }

    /** Есть ли на телефоне такие ярлыки (MIUI/HyperOS). */
    fun supported(context: Context) = KEYS.any { raw(context, it) != null }

    private fun raw(context: Context, key: String): String? = try {
        Settings.Secure.getString(context.contentResolver, key)
    } catch (e: Exception) {
        null
    }

    private fun putRaw(context: Context, key: String, value: String) = try {
        Settings.Secure.putString(context.contentResolver, key, value)
    } catch (e: SecurityException) {
        false
    }

    private fun keyOf(corner: String) = if (corner == LEFT) KEYS[0] else KEYS[1]

    private fun currentKey(context: Context) = KEYS.firstOrNull {
        read(context, it)?.optString("targetPackage") == context.packageName
    }

    /** "left", "right" или null: в каком углу сейчас ярлык сканера. */
    fun corner(context: Context) = when (currentKey(context)) {
        KEYS[0] -> LEFT
        KEYS[1] -> RIGHT
        else -> null
    }

    private fun tagOf(value: String?): String? = value?.let {
        try {
            JSONObject(it).optString("uniqueTag")
        } catch (e: Exception) {
            it
        }
    }

    private fun forget(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val edit = prefs.edit().remove(PREF_KEY).remove(PREF_OTHER_TAG)
        for (key in KEYS) edit.remove(PREF_ORIGINAL + key)
        edit.apply()
    }

    /**
     * Ставит ярлык в угол [corner] ("left"/"right") или убирает его (иначе).
     *
     * При первом размещении запоминается, что стояло в обоих углах. При
     * переносе в другой угол ярлыки меняются местами. «Нет» возвращает оба
     * угла как было; второй — только если в нём всё ещё то, что оставил
     * сканер (его не поменял пользователь или другое приложение).
     */
    fun setCorner(context: Context, corner: String?): Boolean {
        if (!canWrite(context)) return false
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val current = currentKey(context)
        if (corner != LEFT && corner != RIGHT) {
            if (current != null) restoreOriginals(context, current)
            forget(context)
            return true
        }
        val target = keyOf(corner)
        val other = KEYS.first { it != target }
        if (current == target) return true
        if (current == null || KEYS.any { !prefs.contains(PREF_ORIGINAL + it) }) {
            // Свой ярлык (поставленный через adb) в снимок не попадает.
            val edit = prefs.edit()
            for (key in KEYS) {
                val value = raw(context, key)
                val ours = tagOf(value) == tagOf(shortcut(context).toString())
                edit.putString(PREF_ORIGINAL + key, if (value == null || ours) EMPTY_JSON else value)
            }
            edit.apply()
        }
        if (current != null && !putRaw(context, current, raw(context, target) ?: EMPTY_JSON)) {
            return false
        }
        if (!write(context, target)) return false
        prefs.edit()
            .putString(PREF_KEY, target)
            .putString(PREF_OTHER_TAG, tagOf(raw(context, other)))
            .apply()
        return true
    }

    private fun restoreOriginals(context: Context, current: String) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val other = KEYS.first { it != current }
        putRaw(context, current, prefs.getString(PREF_ORIGINAL + current, null) ?: EMPTY_JSON)
        val original = prefs.getString(PREF_ORIGINAL + other, null) ?: return
        val left = prefs.getString(PREF_OTHER_TAG, null) ?: return
        if (tagOf(raw(context, other)) == left) putRaw(context, other, original)
    }

    private fun read(context: Context, key: String): JSONObject? = try {
        Settings.Secure.getString(context.contentResolver, key)?.let(::JSONObject)
    } catch (e: Exception) {
        null
    }

    private fun write(context: Context, key: String) = try {
        Settings.Secure.putString(context.contentResolver, key, shortcut(context).toString())
    } catch (e: SecurityException) {
        false
    }

    /**
     * Запоминает угол со своим ярлыком, а если SystemUI его обнулил, при
     * [restore] записывает обратно. Пустой угол вне окна после загрузки
     * значит, что ярлык убрал пользователь: тогда угол забывается.
     */
    fun sync(context: Context, restore: Boolean) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        for (key in KEYS) {
            val value = read(context, key) ?: continue
            if (value.optString("targetPackage") != context.packageName) continue
            prefs.edit().putString(PREF_KEY, key).apply()
            // Новая сборка могла сменить номера ресурсов иконки и названия.
            val fresh = shortcut(context)
            val stale = value.optString("iconId") != fresh.optString("iconId") ||
                value.optString("nameId") != fresh.optString("nameId")
            if (stale && canWrite(context)) write(context, key)
            return
        }
        val key = prefs.getString(PREF_KEY, null) ?: return
        val value = read(context, key)
        val emptied = value == null || value.optString("uniqueTag") == EMPTY_TAG
        if (!emptied || !restore) {
            // Другой ярлык или пусто не из-за загрузки: выбор пользователя.
            forget(context)
            return
        }
        if (canWrite(context)) write(context, key)
    }
}

/** После загрузки: вернуть ярлык и следить за ним, пока SystemUI стартует. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        if (!LockScreenShortcut.canWrite(context)) return
        LockScreenShortcut.sync(context, restore = true)
        ShortcutWatchJob.schedule(context)
    }
}

/** Срабатывает при изменении настроек ярлыков в окне после загрузки. */
class ShortcutWatchJob : JobService() {
    override fun onStartJob(params: JobParameters?): Boolean {
        val inWindow = LockScreenShortcut.inBootWindow()
        LockScreenShortcut.sync(this, restore = inWindow)
        if (inWindow) schedule(this)
        return false
    }

    override fun onStopJob(params: JobParameters?) = false

    companion object {
        private const val JOB_ID = 1001

        fun schedule(context: Context) {
            val builder = JobInfo.Builder(JOB_ID, ComponentName(context, ShortcutWatchJob::class.java))
            for (key in LockScreenShortcut.KEYS) {
                builder.addTriggerContentUri(
                    JobInfo.TriggerContentUri(Settings.Secure.getUriFor(key), 0),
                )
            }
            builder.setTriggerContentUpdateDelay(200).setTriggerContentMaxDelay(1000)
            context.getSystemService(JobScheduler::class.java)?.schedule(builder.build())
        }
    }
}
