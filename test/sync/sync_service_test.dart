import '../../lib/src/sync/sync_service.dart';
import '../../lib/src/sync/supabase_sync_client.dart';

class _RecordingSyncClient extends SupabaseSyncClient {
  _RecordingSyncClient() : super(fetcher: _fetcher);

  static String? lastTenantId;
  static DateTime? lastSince;

  static Future<List<SyncCustomerDto>> _fetcher({
    required String tenantId,
    required DateTime? since,
  }) async {
    lastTenantId = tenantId;
    lastSince = since;
    return [
      SyncCustomerDto(
        id: '1',
        tenantId: tenantId,
        customerName: 'Sample Customer',
        phone: '09012345678',
        updatedAt: DateTime.utc(2026, 4, 22, 10, 30),
      ),
    ];
  }
}

Future<void> main() async {
  final client = _RecordingSyncClient();
  final service = SyncService(client: client);
  final since = DateTime.utc(2026, 4, 22, 10, 30);

  final response = await service.sync('tenant-123', since);
  if (_RecordingSyncClient.lastTenantId != 'tenant-123') {
    throw StateError(
      'Expected tenant-123, got ${_RecordingSyncClient.lastTenantId}',
    );
  }
  if (_RecordingSyncClient.lastSince != since) {
    throw StateError('Expected $since, got ${_RecordingSyncClient.lastSince}');
  }
  if (response.length != 1) {
    throw StateError('Expected one row, got ${response.length}');
  }
  if (response.first.tenantId != 'tenant-123') {
    throw StateError(
      'Expected tenant-123 row, got ${response.first.tenantId}',
    );
  }
}
