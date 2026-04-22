import '../match/match_engine.dart';
import '../logging/call_log_repository.dart';
import '../notification/notification_service.dart';

class IncomingCallController {
  IncomingCallController({
    required NotificationService notificationService,
    CallLogRepository? callLogRepository,
  })
      : _notificationService = notificationService,
        _callLogRepository = callLogRepository;

  final NotificationService _notificationService;
  final CallLogRepository? _callLogRepository;

  Future<void> handleMatch(
    MatchResult matchResult, {
    String? customerName,
    List<String> candidateNames = const [],
    String? tenantId,
    String? incomingNumberRaw,
    String? incomingNumberNormalized,
  }) async {
    switch (matchResult.type) {
      case MatchType.exact:
        await _notificationService.showExactCustomer(
          customerName ?? '顧客名不明',
        );
        break;
      case MatchType.fuzzy:
        await _notificationService.showFuzzyCustomer(
          customerName ?? '顧客名不明',
        );
        break;
      case MatchType.multi:
        await _notificationService.showCandidateNotification(candidateNames);
        break;
      case MatchType.none:
        await _notificationService.showUnregistered();
        break;
    }

    if (_callLogRepository == null ||
        tenantId == null ||
        incomingNumberRaw == null) {
      return;
    }

    await _callLogRepository.writeLog(
      tenantId: tenantId,
      incomingNumberRaw: incomingNumberRaw,
      incomingNumberNormalized: incomingNumberNormalized,
      matchType: matchResult.type.name,
      matchedCustomerIds: matchResult.customerIds,
    );
  }
}
