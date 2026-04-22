class CallLogEntry {
  const CallLogEntry({
    required this.tenantId,
    required this.incomingNumberRaw,
    required this.incomingNumberNormalized,
    required this.matchType,
    required this.matchedCustomerIds,
    required this.createdAt,
  });

  final String tenantId;
  final String incomingNumberRaw;
  final String? incomingNumberNormalized;
  final String matchType;
  final List<String> matchedCustomerIds;
  final DateTime createdAt;
}

class CallLogRepository {
  final List<CallLogEntry> entries = [];

  Future<void> writeLog({
    required String tenantId,
    required String incomingNumberRaw,
    required String? incomingNumberNormalized,
    required String matchType,
    required List<String> matchedCustomerIds,
    DateTime? createdAt,
  }) async {
    entries.add(
      CallLogEntry(
        tenantId: tenantId,
        incomingNumberRaw: incomingNumberRaw,
        incomingNumberNormalized: incomingNumberNormalized,
        matchType: matchType,
        matchedCustomerIds: List<String>.unmodifiable(matchedCustomerIds),
        createdAt: createdAt ?? DateTime.now().toUtc(),
      ),
    );
  }
}
