package com.jabaxi.manager

import android.app.Notification
import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper

/**
 * While the app is closed Firebase draws the pushes itself, and Android runs their lines together on the folded row and
 * cuts them with "...". This leaves the first line alone there and every line once it is opened (the owner's ask,
 * 2026-12-31): the same row, without a second sound, and its tap stays Firebase's. The same file in the six apps.
 */
class FirstLineReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return
        // Firebase hears of the push beside this receiver, before or after it: its row is looked for over a few seconds
        val main = Handler(Looper.getMainLooper())
        for (wait in longArrayOf(100, 300, 700, 1500, 3000, 6000)) {
            main.postDelayed({ keepFirstLines(context.applicationContext) }, wait)
        }
    }

    private fun keepFirstLines(context: Context) {
        val manager = context.getSystemService(NotificationManager::class.java)
        val rows = manager.activeNotifications
        // Firebase numbers all its rows 0; the app never does
        for (row in rows.filter { it.id == 0 && it.tag != null }) {
            val lines = row.notification.extras.getCharSequence(Notification.EXTRA_TEXT)?.lines() ?: continue
            if (lines.size < 2) continue
            val firstLineOnly = Notification.Builder.recoverBuilder(context, row.notification)
                .setContentText(lines.first())
                .setOnlyAlertOnce(true)
                .build()
            manager.notify(row.tag, row.id, firstLineOnly)
            // It takes the place of what the app drew before for the same order or payment
            rows.filter { it.tag == row.tag && it.id != 0 }.forEach { manager.cancel(it.tag, it.id) }
        }
    }
}
