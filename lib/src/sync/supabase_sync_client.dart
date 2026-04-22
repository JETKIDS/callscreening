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
  SupabaseSyncClient({
    FetchCustomersDelta? fetcher,
    List<SyncCustomerDto>? seedData,
  })  : _fetcher = fetcher,
        _seedData = seedData ?? const [];

  final FetchCustomersDelta? _fetcher;
  final List<SyncCustomerDto> _seedData;

  Future<List<SyncCustomerDto>> fetchCustomersDelta({
    required String tenantId,
    required DateTime? since,
  }) async {
    final fetcher = _fetcher;
    if (fetcher != null) {
      return fetcher(tenantId: tenantId, since: since);
    }

    return _seedData.where((customer) {
      if (customer.tenantId != tenantId) {
        return false;
      }
      if (since == null) {
        return true;
      }
      return customer.updatedAt.isAfter(since);
    }).toList();
  }
}
