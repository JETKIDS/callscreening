class SyncCustomerDto {
  const SyncCustomerDto({
    required this.id,
    required this.tenantId,
    required this.customerName,
    required this.phone,
    required this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String customerName;
  final String? phone;
  final DateTime updatedAt;
}

typedef FetchCustomersDelta = Future<List<SyncCustomerDto>> Function({
  required String tenantId,
  required DateTime? since,
});

class SupabaseSyncClient {
  const SupabaseSyncClient({FetchCustomersDelta? fetcher})
      : _fetcher = fetcher ?? _defaultFetcher;

  final FetchCustomersDelta _fetcher;

  Future<List<SyncCustomerDto>> fetchCustomersDelta({
    required String tenantId,
    required DateTime? since,
  }) {
    return _fetcher(tenantId: tenantId, since: since);
  }

  static Future<List<SyncCustomerDto>> _defaultFetcher({
    required String tenantId,
    required DateTime? since,
  }) async {
    return const [];
  }
}
