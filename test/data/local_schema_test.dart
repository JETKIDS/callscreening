import '../../lib/src/data/local/app_database.dart';

Future<void> main() async {
  final database = AppDatabase();
  final tableNames = database.localTables.map((table) => table.name).toSet();

  const expectedNames = {
    'customers_local',
    'sync_state',
    'call_logs',
  };

  if (!tableNames.containsAll(expectedNames)) {
    throw StateError('Expected local tables $expectedNames, got $tableNames');
  }
}
