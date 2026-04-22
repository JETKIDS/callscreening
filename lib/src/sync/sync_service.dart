import 'supabase_sync_client.dart';

class SyncService {
  SyncService({required SyncClient client}) : _client = client;

  final SyncClient _client;

  Future<SyncDeltaResponse> fetchTenantDelta({
    required String tenantId,
    DateTime? since,
  }) {
    return _client.fetchDelta(
      SyncDeltaRequest(
        tenantId: tenantId,
        since: since,
      ),
    );
  }
}
