package com.fumisama.callscreening.call_screening_service

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class IncomingCallBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (
            intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            context.getSharedPreferences(
                IncomingCallBridgeService.PREFERENCES_NAME,
                Context.MODE_PRIVATE
            ).edit().putLong("last_boot_recovery_at", System.currentTimeMillis()).apply()
        }
    }
}
