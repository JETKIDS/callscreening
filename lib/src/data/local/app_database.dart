import 'tables/call_logs.dart';
import 'tables/customers_local.dart';
import 'tables/sync_state.dart';

class AppDatabase {
  AppDatabase() : localTables = const [CustomersLocalTable(), SyncStateTable(), CallLogsTable()];

  final List<LocalTableDefinition> localTables;

  final Map<String, Object?> _configValues = {};

  void writeConfigValue(String key, Object? value) {
    _configValues[key] = value;
  }

  Object? readConfigValue(String key) {
    return _configValues[key];
  }
}
