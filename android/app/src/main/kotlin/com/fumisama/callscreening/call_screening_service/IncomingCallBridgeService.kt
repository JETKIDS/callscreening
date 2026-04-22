package com.fumisama.callscreening.call_screening_service

import android.content.Context
import android.content.Intent
import android.telecom.Call
import android.telecom.CallScreeningService

class IncomingCallBridgeService : CallScreeningService() {
    override fun onScreenCall(callDetails: Call.Details) {
        val incomingNumber = callDetails.handle?.schemeSpecificPart ?: return

        getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_LAST_INCOMING_NUMBER, incomingNumber)
            .apply()

        sendBroadcast(
            Intent(ACTION_INCOMING_CALL)
                .setPackage(packageName)
                .putExtra(EXTRA_NUMBER, incomingNumber)
        )

        respondToCall(callDetails, CallResponse.Builder().build())
    }

    companion object {
        const val ACTION_INCOMING_CALL =
            "com.fumisama.callscreening.call_screening_service.ACTION_INCOMING_CALL"
        const val EXTRA_NUMBER = "number"
        const val PREFERENCES_NAME = "incoming_call_bridge"
        const val KEY_LAST_INCOMING_NUMBER = "last_incoming_number"
    }
}
