import '../../lib/src/sync/sync_service.dart';
import '../../lib/src/sync/supabase_sync_client.dart';

class _FakeSyncClient implements SyncClient {
  SyncDeltaRequest? lastRequest;

  @override
  Future<SyncDeltaResponse> fetchDelta(SyncDeltaRequest request) async {
    lastRequest = request;
    return const SyncDeltaResponse(tenantId: 'tenant-123', changes: []);
  }
}

Future<void> main() async {
  final client = _FakeSyncClient();
  final service = SyncService(client: client);
  final since = DateTime.utc(2026, 4, 22, 10, 30);

  final response = await service.fetchTenantDelta(
    tenantId: 'tenant-123',
    since: since,
  );

  final request = client.lastRequest;
  if (request == null) {
    throw StateError('Expected the sync client to receive a delta request.');
  }

  if (request.tenantId != 'tenant-123') {
    throw StateError('Expected tenant-123, got ${request.tenantId}');
  }

  if (request.since != since) {
    throw StateError('Expected $since, got ${request.since}');
  }

  if (response.tenantId != 'tenant-123') {
    throw StateError('Expected tenant-123, got ${response.tenantId}');
  }
}
