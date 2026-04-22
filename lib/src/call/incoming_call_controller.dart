import '../match/match_engine.dart';
import '../notification/notification_service.dart';

class IncomingCallController {
  IncomingCallController({required NotificationService notificationService})
      : _notificationService = notificationService;

  final NotificationService _notificationService;

  Future<void> handleMatch(
    MatchResult matchResult, {
    String? customerName,
    List<String> candidateNames = const [],
  }) async {
    switch (matchResult.type) {
      case MatchType.exact:
        await _notificationService.showExactCustomer(
          customerName ?? '顧客名不明',
        );
        return;
      case MatchType.fuzzy:
        await _notificationService.showFuzzyCustomer(
          customerName ?? '顧客名不明',
        );
        return;
      case MatchType.multi:
        await _notificationService.showCandidateNotification(candidateNames);
        return;
      case MatchType.none:
        await _notificationService.showUnregistered();
        return;
    }
  }
}
