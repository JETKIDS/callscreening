import 'package:flutter/foundation.dart';

import 'notification_service.dart';

class ConsoleNotificationService implements NotificationService {
  @override
  Future<void> showCandidateNotification(List<String> candidateNames) async {
    debugPrint('Incoming call multi candidate: $candidateNames');
  }

  @override
  Future<void> showExactCustomer(String customerName) async {
    debugPrint('Incoming call exact customer: $customerName');
  }

  @override
  Future<void> showFuzzyCustomer(String customerName) async {
    debugPrint('Incoming call fuzzy customer: $customerName');
  }

  @override
  Future<void> showUnregistered() async {
    debugPrint('Incoming call unregistered');
  }
}
