import 'package:flutter/services.dart';

class CallEventChannel {
  CallEventChannel({
    EventChannel? eventChannel,
  }) : _eventChannel = eventChannel ??
            const EventChannel('call_screening_service/incoming_calls');

  final EventChannel _eventChannel;

  Stream<String> incomingCalls() {
    return _eventChannel
        .receiveBroadcastStream()
        .where((event) => event is String)
        .map((event) => event as String);
  }
}
