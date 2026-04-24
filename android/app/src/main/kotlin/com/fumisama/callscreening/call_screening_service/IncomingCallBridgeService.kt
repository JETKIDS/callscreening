package com.fumisama.callscreening.call_screening_service

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.telecom.Call
import android.telecom.CallScreeningService
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

class IncomingCallBridgeService : CallScreeningService() {
    override fun onScreenCall(callDetails: Call.Details) {
        val incomingNumber = callDetails.handle?.schemeSpecificPart ?: "非通知/番号不明"
        Log.i(LOG_TAG, "onScreenCall invoked. number=$incomingNumber")

        getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_LAST_INCOMING_NUMBER, incomingNumber)
            .apply()

        sendBroadcast(
            Intent(ACTION_INCOMING_CALL)
                .setPackage(packageName)
                .putExtra(EXTRA_NUMBER, incomingNumber)
        )
        showIncomingNotification(incomingNumber)
        Log.i(LOG_TAG, "native notification posted")

        respondToCall(callDetails, CallResponse.Builder().build())
    }

    private fun showIncomingNotification(incomingNumber: String) {
        ensureNotificationChannel()
        val notification = NotificationCompat.Builder(this, NOTIFICATION_CHANNEL_ID)
            .setSmallIcon(android.R.drawable.sym_call_incoming)
            .setContentTitle("着信を検出しました")
            .setContentText(incomingNumber)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .build()

        try {
            NotificationManagerCompat.from(this).notify(NOTIFICATION_ID, notification)
        } catch (e: SecurityException) {
            Log.e(LOG_TAG, "notification permission denied", e)
        }
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return
        }
        val channel = NotificationChannel(
            NOTIFICATION_CHANNEL_ID,
            "Call Screening",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "Incoming call notifications from screening service"
        }
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(channel)
    }

    companion object {
        const val ACTION_INCOMING_CALL =
            "com.fumisama.callscreening.call_screening_service.ACTION_INCOMING_CALL"
        const val EXTRA_NUMBER = "number"
        const val PREFERENCES_NAME = "incoming_call_bridge"
        const val KEY_LAST_INCOMING_NUMBER = "last_incoming_number"
        const val NOTIFICATION_CHANNEL_ID = "incoming_call_native"
        const val NOTIFICATION_ID = 21001
        const val LOG_TAG = "IncomingCallBridge"
    }
}
