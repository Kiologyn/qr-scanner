package com.kiologyn.qr_scanner

import android.app.Activity
import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings

/**
 * Разрешения Xiaomi (MIUI/HyperOS), которых нет в обычном Android: показ на
 * экране блокировки и автозапуск. Это их собственные app ops; открытого API
 * для проверки нет, поэтому checkOpNoThrow вызывается через рефлексию.
 */
object MiuiPermissions {
    /** Автозапуск: без него после перезагрузки не придёт BOOT_COMPLETED. */
    const val OP_AUTOSTART = 10008

    /** «Экран блокировки» в «Других разрешениях»: без него нет showWhenLocked. */
    const val OP_SHOW_WHEN_LOCKED = 10020

    fun isXiaomi() = Build.MANUFACTURER.equals("Xiaomi", ignoreCase = true)

    /** Разрешено ли; null, если не Xiaomi или узнать не удалось. */
    fun allowed(context: Context, op: Int): Boolean? {
        if (!isXiaomi()) return null
        return try {
            val ops = context.getSystemService(AppOpsManager::class.java) ?: return null
            val check = AppOpsManager::class.java.getMethod(
                "checkOpNoThrow",
                Int::class.javaPrimitiveType,
                Int::class.javaPrimitiveType,
                String::class.java,
            )
            check.invoke(ops, op, Process.myUid(), context.packageName) == AppOpsManager.MODE_ALLOWED
        } catch (e: Exception) {
            null
        }
    }

    /** «Другие разрешения» приложения, где есть «Экран блокировки». */
    fun openPermissionEditor(activity: Activity) {
        val editor = Intent("miui.intent.action.APP_PERM_EDITOR")
            .putExtra("extra_pkgname", activity.packageName)
        try {
            activity.startActivity(editor)
        } catch (e: RuntimeException) {
            // Нет экрана (ActivityNotFoundException) или он закрыт (SecurityException).
            openAppDetails(activity)
        }
    }

    /**
     * Экран «Автозапуск» Центра безопасности: список приложений с
     * переключателями. Страницы для одного приложения он наружу не даёт, а на
     * странице приложения в HyperOS переключателя автозапуска нет.
     */
    fun openAutostart(activity: Activity) {
        val list = Intent("miui.intent.action.OP_AUTO_START")
            .addCategory(Intent.CATEGORY_DEFAULT)
        try {
            activity.startActivity(list)
        } catch (e: RuntimeException) {
            // Нет экрана (ActivityNotFoundException) или он закрыт (SecurityException).
            openAppDetails(activity)
        }
    }

    /** Страница приложения: запасной путь, если экранов Xiaomi нет. */
    fun openAppDetails(activity: Activity) {
        activity.startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", activity.packageName, null)),
        )
    }
}
