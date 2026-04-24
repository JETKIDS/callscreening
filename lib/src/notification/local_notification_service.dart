import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notification_service.dart';

class LocalNotificationService implements NotificationService {
  LocalNotificationService(this._plugin);

  static const AndroidNotificationDetails _details = AndroidNotificationDetails(
    'incoming_call_channel',
    'Incoming call lookup',
    channelDescription: 'Incoming call customer lookup result',
    importance: Importance.max,
    priority: Priority.high,
  );

  final FlutterLocalNotificationsPlugin _plugin;
  int _nextId = 1;

  static Future<LocalNotificationService> create() async {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    final android =
        plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    await android?.requestNotificationsPermission();

    return LocalNotificationService(plugin);
  }

  @override
  Future<void> showCandidateNotification(List<String> candidateNames) {
    final title = '着信: 候補が複数あります';
    final body = candidateNames.join(' / ');
    return _show(title, body);
  }

  @override
  Future<void> showExactCustomer(String customerName) {
    return _show('着信: 顧客名を検出', customerName);
  }

  @override
  Future<void> showFuzzyCustomer(String customerName) {
    return _show('着信: 類似候補を検出', customerName);
  }

  @override
  Future<void> showUnregistered() {
    return _show('着信: 未登録番号', '顧客情報が見つかりませんでした');
  }

  Future<void> _show(String title, String body) {
    return _plugin.show(
      _nextId++,
      title,
      body,
      const NotificationDetails(android: _details),
    );
  }
}
