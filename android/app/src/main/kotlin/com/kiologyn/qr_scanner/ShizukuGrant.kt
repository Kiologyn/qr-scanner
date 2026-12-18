package com.kiologyn.qr_scanner

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import rikka.shizuku.Shizuku

/**
 * Разовая выдача WRITE_SECURE_SETTINGS через Shizuku, без компьютера.
 *
 * Shizuku запускается через отладку по Wi-Fi на самом телефоне и выполняет
 * команды с правами adb. Приложение просит у него доступ и выполняет те же
 * команды, что и с компьютера: pm grant, а на Xiaomi ещё автозапуск и показ на
 * экране блокировки. Разрешение остаётся и после остановки Shizuku.
 */
object ShizukuGrant {
    private const val PACKAGE = "moe.shizuku.privileged.api"
    private const val REQUEST_CODE = 42

    /** "running", "installed" или "absent". */
    fun status(context: Context) = when {
        ping() -> "running"
        installed(context) -> "installed"
        else -> "absent"
    }

    private fun ping() = try {
        Shizuku.pingBinder()
    } catch (e: Exception) {
        false
    }

    private fun installed(context: Context) = try {
        context.packageManager.getPackageInfo(PACKAGE, 0)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    /** Итог в [done]: "ok", "denied", "not_running" или "failed". */
    fun grant(context: Context, done: (String) -> Unit) {
        if (!ping()) return done("not_running")
        if (Shizuku.isPreV11()) return done("failed")
        if (Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED) {
            return run(context, done)
        }
        val listener = object : Shizuku.OnRequestPermissionResultListener {
            override fun onRequestPermissionResult(requestCode: Int, grantResult: Int) {
                if (requestCode != REQUEST_CODE) return
                Shizuku.removeRequestPermissionResultListener(this)
                if (grantResult == PackageManager.PERMISSION_GRANTED) {
                    run(context, done)
                } else {
                    done("denied")
                }
            }
        }
        Shizuku.addRequestPermissionResultListener(listener)
        Shizuku.requestPermission(REQUEST_CODE)
    }

    private fun run(context: Context, done: (String) -> Unit) {
        val pkg = context.packageName
        Thread {
            val ok = try {
                exec("pm", "grant", pkg, Manifest.permission.WRITE_SECURE_SETTINGS) == 0
            } catch (e: Exception) {
                false
            }
            if (ok && LockScreenShortcut.supported(context)) {
                // MIUI: 10008 автозапуск (ярлык после перезагрузки),
                // 10020 показ на экране блокировки.
                for (op in listOf("10008", "10020")) {
                    runCatching { exec("appops", "set", pkg, op, "allow") }
                }
            }
            Handler(Looper.getMainLooper()).post { done(if (ok) "ok" else "failed") }
        }.start()
    }

    /**
     * Команда с правами Shizuku. Shizuku.newProcess закрыт в API 13 ради
     * UserService, но для пары разовых команд сервис избыточен.
     */
    private fun exec(vararg command: String): Int {
        val method = Shizuku::class.java.getDeclaredMethod(
            "newProcess",
            Array<String>::class.java,
            Array<String>::class.java,
            String::class.java,
        )
        method.isAccessible = true
        val process = method.invoke(null, command, null, null) as Process
        return process.waitFor()
    }
}
