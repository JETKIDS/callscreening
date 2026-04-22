import 'package:flutter_test/flutter_test.dart';

import 'package:call_screening_service/src/call/incoming_call_controller.dart';
import 'package:call_screening_service/src/logging/call_log_repository.dart';
import 'package:call_screening_service/src/match/match_engine.dart';
import 'package:call_screening_service/src/notification/notification_service.dart';

void main() {
  test('writes a call log when a match is handled', () async {
    final notification = _RecordingNotificationService();
    final repository = CallLogRepository();
    final controller = IncomingCallController(
      notificationService: notification,
      callLogRepository: repository,
    );

    await controller.handleMatch(
      const MatchResult(MatchType.multi, ['customer-1', 'customer-2']),
      tenantId: 'tenant-123',
      incomingNumberRaw: '+81 90 1111 2222',
      incomingNumberNormalized: '09011112222',
      candidateNames: const ['Alex Company', 'Bree Corp'],
    );

    expect(repository.entries.length, 1);
    final entry = repository.entries.single;
    expect(entry.tenantId, 'tenant-123');
    expect(entry.incomingNumberRaw, '+81 90 1111 2222');
    expect(entry.incomingNumberNormalized, '09011112222');
    expect(entry.matchType, 'multi');
    expect(entry.matchedCustomerIds, ['customer-1', 'customer-2']);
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
