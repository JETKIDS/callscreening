abstract class NotificationService {
  Future<void> showExactCustomer(String customerName);

  Future<void> showFuzzyCustomer(String customerName);

  Future<void> showCandidateNotification(List<String> candidateNames);

  Future<void> showUnregistered();
}
