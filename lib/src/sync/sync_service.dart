import 'supabase_sync_client.dart';

class SyncService {
  SyncService({required SupabaseSyncClient client}) : _client = client;

  final SupabaseSyncClient _client;

  Future<List<SyncCustomerDto>> sync(String tenantId, DateTime? since) {
    return _client.fetchCustomersDelta(tenantId: tenantId, since: since);
  }
}
