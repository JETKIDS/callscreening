class SyncDeltaRequest {
  const SyncDeltaRequest({
    required this.tenantId,
    this.since,
  });

  final String tenantId;
  final DateTime? since;
}

class SyncDeltaResponse {
  const SyncDeltaResponse({
    required this.tenantId,
    required this.changes,
  });

  final String tenantId;
  final List<Object?> changes;
}

abstract class SyncClient {
  Future<SyncDeltaResponse> fetchDelta(SyncDeltaRequest request);
}

typedef SyncDeltaFetcher = Future<SyncDeltaResponse> Function(SyncDeltaRequest request);

class SupabaseSyncClient implements SyncClient {
  const SupabaseSyncClient({SyncDeltaFetcher? fetcher})
      : _fetcher = fetcher ?? _defaultFetcher;

  final SyncDeltaFetcher _fetcher;

  @override
  Future<SyncDeltaResponse> fetchDelta(SyncDeltaRequest request) {
    return _fetcher(request);
  }

  static Future<SyncDeltaResponse> _defaultFetcher(SyncDeltaRequest request) async {
    return SyncDeltaResponse(tenantId: request.tenantId, changes: const []);
  }
}
