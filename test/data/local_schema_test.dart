import 'package:call_screening_service/src/data/local/app_database.dart';

Future<void> main() async {
  final database = AppDatabase();
  final tableByName = {
    for (final table in database.localTables) table.name: table,
  };

  const expectedNames = <String>{
    'customers_local',
    'sync_state',
    'call_logs',
  };

  final tableNames = tableByName.keys.toSet();
  if (!tableNames.containsAll(expectedNames)) {
    throw StateError('Expected local tables $expectedNames, got $tableNames');
  }

  final customersColumns = tableByName['customers_local']!
      .columns
      .map((column) => column.name)
      .toSet();
  const expectedCustomersColumns = <String>{
    'id',
    'tenant_id',
    'customer_name',
    'phone_raw',
    'phone_normalized',
    'updated_at',
  };
  if (!customersColumns.containsAll(expectedCustomersColumns)) {
    throw StateError(
      'Expected customers_local columns $expectedCustomersColumns, got $customersColumns',
    );
  }

  final syncColumns = tableByName['sync_state']!
      .columns
      .map((column) => column.name)
      .toSet();
  const expectedSyncColumns = <String>{
    'tenant_id',
    'last_synced_at',
    'sync_status',
    'last_error',
  };
  if (!syncColumns.containsAll(expectedSyncColumns)) {
    throw StateError(
      'Expected sync_state columns $expectedSyncColumns, got $syncColumns',
    );
  }

  final callLogsColumns = tableByName['call_logs']!
      .columns
      .map((column) => column.name)
      .toSet();
  const expectedCallLogsColumns = <String>{
    'id',
    'tenant_id',
    'incoming_number_raw',
    'incoming_number_normalized',
    'match_type',
    'matched_customer_ids',
    'created_at',
  };
  if (!callLogsColumns.containsAll(expectedCallLogsColumns)) {
    throw StateError(
      'Expected call_logs columns $expectedCallLogsColumns, got $callLogsColumns',
    );
  }
}
