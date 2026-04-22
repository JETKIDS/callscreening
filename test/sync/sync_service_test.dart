import 'package:call_screening_service/src/sync/supabase_sync_client.dart';
import 'package:call_screening_service/src/sync/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sync fetches tenant scoped rows newer than cursor', () async {
    final client = SupabaseSyncClient(
      seedData: [
        SyncCustomerDto(
          id: '1',
          tenantId: 'tenant-123',
          customerName: 'Alpha',
          phone: '09011112222',
          updatedAt: DateTime.utc(2026, 4, 22, 10, 20),
        ),
        SyncCustomerDto(
          id: '2',
          tenantId: 'tenant-123',
          customerName: 'Beta',
          phone: '09033334444',
          updatedAt: DateTime.utc(2026, 4, 22, 11, 0),
        ),
        SyncCustomerDto(
          id: '3',
          tenantId: 'tenant-999',
          customerName: 'Gamma',
          phone: '09055556666',
          updatedAt: DateTime.utc(2026, 4, 22, 11, 30),
        ),
      ],
    );
    final service = SyncService(client: client);
    final since = DateTime.utc(2026, 4, 22, 10, 30);

    final result = await service.sync('tenant-123', since);

    expect(result.length, 1);
    expect(result.first.id, '2');
    expect(result.first.tenantId, 'tenant-123');
  });
}
