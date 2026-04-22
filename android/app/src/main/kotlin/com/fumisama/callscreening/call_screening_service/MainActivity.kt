package com.fumisama.callscreening.call_screening_service

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity(), EventChannel.StreamHandler {
    private var incomingReceiver: BroadcastReceiver? = null
    private var eventSink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "call_screening_service/incoming_calls"
        ).setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events

        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                val number = intent?.getStringExtra(IncomingCallBridgeService.EXTRA_NUMBER)
                if (!number.isNullOrEmpty()) {
                    eventSink?.success(number)
                }
            }
        }
        incomingReceiver = receiver

        val filter = IntentFilter(IncomingCallBridgeService.ACTION_INCOMING_CALL)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(receiver, filter)
        }

        val lastNumber = getSharedPreferences(
            IncomingCallBridgeService.PREFERENCES_NAME,
            Context.MODE_PRIVATE
        ).getString(IncomingCallBridgeService.KEY_LAST_INCOMING_NUMBER, null)
        if (!lastNumber.isNullOrEmpty()) {
            eventSink?.success(lastNumber)
        }
    }

    override fun onCancel(arguments: Any?) {
        incomingReceiver?.let { unregisterReceiver(it) }
        incomingReceiver = null
        eventSink = null
    }
}
