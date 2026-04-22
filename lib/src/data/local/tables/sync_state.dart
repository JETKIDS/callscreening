import 'customers_local.dart';

class SyncStateTable extends LocalTableDefinition {
  const SyncStateTable() : super('sync_state');

  @override
  List<LocalColumnDefinition> get columns => const [
        LocalColumnDefinition(name: 'tenant_id', type: 'text'),
        LocalColumnDefinition(name: 'last_synced_at', type: 'datetime', nullable: true),
        LocalColumnDefinition(name: 'sync_status', type: 'text'),
        LocalColumnDefinition(name: 'last_error', type: 'text', nullable: true),
      ];
}
