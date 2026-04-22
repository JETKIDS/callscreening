import 'package:flutter_test/flutter_test.dart';

import 'package:call_screening_service/src/call/incoming_call_controller.dart';
import 'package:call_screening_service/src/match/match_engine.dart';
import 'package:call_screening_service/src/notification/notification_service.dart';

void main() {
  test('multi-match shows candidate notification with candidate names', () async {
    final notification = _RecordingNotificationService();
    final controller = IncomingCallController(notificationService: notification);

    await controller.handleMatch(
      const MatchResult(MatchType.multi, ['customer-1', 'customer-2']),
      candidateNames: const ['Alex Company', 'Bree Corp'],
    );

    expect(notification.events, ['candidates:Alex Company,Bree Corp']);
  });
}

class _RecordingNotificationService implements NotificationService {
  final List<String> events = [];

  @override
  Future<void> showExactCustomer(String customerName) async {
    events.add('exact:$customerName');
  }

  @override
  Future<void> showFuzzyCustomer(String customerName) async {
    events.add('fuzzy:$customerName');
  }

  @override
  Future<void> showCandidateNotification(List<String> candidateNames) async {
    events.add('candidates:${candidateNames.join(',')}');
  }

  @override
  Future<void> showUnregistered() async {
    events.add('unregistered');
  }
}
